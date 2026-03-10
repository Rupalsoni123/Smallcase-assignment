mock_provider "aws" {}

run "compute_module_tests" {
  command = plan

  module {
    source = "./modules/compute"
  }

  variables {
    environment                 = "test-env"
    vpc_id                      = "vpc-12345"
    subnet_id                   = "subnet-12345"
    associate_public_ip_address = true
    instance_name_prefix        = "ec2-app"
    tags                        = {}

    compute_config = {
      instance_type     = "t2.micro"
      instance_count    = 1
      allowed_ssh_cidrs = ["0.0.0.0/0"]
      user_data         = null
    }

    ami_config = {
      id          = null
      most_recent = true
      owners      = ["amazon"]
      filters = [
        {
          name   = "name"
          values = ["amzn2-ami-hvm-*-x86_64-gp2"]
        }
      ]
    }

    security_group_config = {
      name_prefix             = "sg-"
      name                    = "sg-test"
      description             = "Test SG"
      ssh_port                = 22
      ssh_protocol            = "tcp"
      ssh_ingress_description = "SSH"
      app_ingress_rules       = []
      egress_rules            = []
    }
  }

  # Property 6: Dynamic AMI selection
  assert {
    condition     = data.aws_ami.amazon_linux_2.most_recent == true
    error_message = "Property 6: Did not dynamically query AMI"
  }

  # Property 7: AMI filter compliance
  assert {
    condition     = length(data.aws_ami.amazon_linux_2.filter) > 0
    error_message = "Property 7: AMI filters were not applied"
  }

  # Property 8: Public IP assignment
  assert {
    condition     = aws_instance.smallcase_ec2[0].associate_public_ip_address == true
    error_message = "Property 8: Public IP was not assigned to the instance"
  }

  # Property 9: Security group association (known attribute checking)
  assert {
    condition     = aws_security_group.smallcase_sg.vpc_id == "vpc-12345"
    error_message = "Property 9: Instance security group not attached to proper VPC"
  }
}
