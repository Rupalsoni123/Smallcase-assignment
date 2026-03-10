# Data source to dynamically query the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = var.ami_config.most_recent
  owners      = var.ami_config.owners

  dynamic "filter" {
    for_each = var.ami_config.filters
    content {
      name   = filter.value.name
      values = filter.value.values
    }
  }
}

# Security group for EC2 instances
resource "aws_security_group" "smallcase_sg" {
  name_prefix = "${var.environment}-${var.security_group_config.name_prefix}"
  description = var.security_group_config.description
  vpc_id      = var.vpc_id

  # Conditional SSH access based on allowed_ssh_cidrs
  dynamic "ingress" {
    for_each = length(var.compute_config.allowed_ssh_cidrs) > 0 ? [1] : []
    content {
      description = var.security_group_config.ssh_ingress_description
      from_port   = var.security_group_config.ssh_port
      to_port     = var.security_group_config.ssh_port
      protocol    = var.security_group_config.ssh_protocol
      cidr_blocks = var.compute_config.allowed_ssh_cidrs
    }
  }

  # Application port ingress
  dynamic "ingress" {
    for_each = var.security_group_config.app_ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  # Egress rules
  dynamic "egress" {
    for_each = var.security_group_config.egress_rules
    content {
      description = egress.value.description
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = egress.value.cidr_blocks
    }
  }

  tags = merge(
    var.tags,
    {
      Name        = "${var.environment}-${var.security_group_config.name}"
      Environment = var.environment
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# Generate a secure private key natively
resource "tls_private_key" "smallcase_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Register the public key in AWS as a Key Pair
resource "aws_key_pair" "smallcase_keypair" {
  key_name   = "${var.environment}-${var.instance_name_prefix}-key"
  public_key = tls_private_key.smallcase_key.public_key_openssh
}

# Export the private key as a local `.pem` file for manual user access
resource "local_file" "smallcase_pem" {
  content         = tls_private_key.smallcase_key.private_key_pem
  filename        = "${path.root}/${var.environment}-${var.instance_name_prefix}-key.pem"
  file_permission = "0600"
}

# EC2 instance resource with count for conditional creation
resource "aws_instance" "smallcase_ec2" {
  count = var.compute_config.instance_count

  ami                         = try(coalesce(var.ami_config.id, data.aws_ami.amazon_linux_2.id), data.aws_ami.amazon_linux_2.id)
  instance_type               = var.compute_config.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.smallcase_sg.id]
  associate_public_ip_address = var.associate_public_ip_address
  key_name                    = aws_key_pair.smallcase_keypair.key_name
  user_data                   = try(var.compute_config.user_data, null)

  tags = merge(
    var.tags,
    {
      Name        = "${var.environment}-${var.instance_name_prefix}-${count.index + 1}"
      Environment = var.environment
    }
  )

  # Connection block for provisioners
  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = tls_private_key.smallcase_key.private_key_pem
    host        = self.public_ip
    timeout     = "5m"
  }

  # File provisioner to copy application files to EC2 instance
  provisioner "file" {
    source      = "${path.root}/../application"
    destination = "/home/ec2-user/application"
  }

  # Remote-exec provisioner to install Docker
  provisioner "remote-exec" {
    inline = [
      "sudo yum update -y",
      "sudo yum install -y docker",
      "sudo systemctl start docker",
      "sudo systemctl enable docker",
      "sudo usermod -aG docker ec2-user"
    ]
  }

  # Remote-exec provisioner to build Docker image
  provisioner "remote-exec" {
    inline = [
      "cd /home/ec2-user/application",
      "sudo docker build -t smallcase-app:latest ."
    ]
  }

  # Remote-exec provisioner to run Docker container
  provisioner "remote-exec" {
    inline = [
      "sudo docker run -d -p 8081:8081 --name smallcase-app smallcase-app:latest"
    ]
  }
}
