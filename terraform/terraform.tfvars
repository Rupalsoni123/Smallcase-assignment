aws_config = {
  region      = "us-east-1"
  environment = "dev"
}

network_config = {
  vpc_cidr            = "10.0.0.0/16"
  availability_zones  = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
}

compute_config = {
  instance_type               = "t2.micro"
  instance_count              = 1
  allowed_ssh_cidrs           = ["0.0.0.0/0"]
  user_data                   = null
  associate_public_ip_address = true
  instance_name_prefix        = "ec2-app"
  tags                        = {}
}

ami_config = {
  id          = null
  most_recent = true
  owners      = ["amazon"]
  filters = [
    {
      name   = "name"
      values = ["amzn2-ami-hvm-*-x86_64-gp2"]
    },
    {
      name   = "virtualization-type"
      values = ["hvm"]
    },
    {
      name   = "architecture"
      values = ["x86_64"]
    },
    {
      name   = "root-device-type"
      values = ["ebs"]
    }
  ]
}

security_group_config = {
  name_prefix             = "ec2-sg-"
  name                    = "ec2-sg"
  description             = "Security group for EC2 instances"
  ssh_port                = 22
  ssh_protocol            = "tcp"
  ssh_ingress_description = "SSH access"
  app_ingress_rules = [
    {
      description = "Application port"
      from_port   = 8081
      to_port     = 8081
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
  egress_rules = [
    {
      description = "Allow all outbound traffic"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

storage_config = {
  kms_key_alias = "alias/smallcase-ebs-encryption"
  volume_size   = 20
  volume_type   = "gp3"
  device_name   = "/dev/xvdf"
}
