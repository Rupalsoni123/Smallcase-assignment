# Root Terraform Variables
# Define all configurable parameters for the infrastructure using complex objects

variable "aws_config" {
  description = "AWS provider configuration"
  type = object({
    region      = string
    environment = string
  })
}

variable "network_config" {
  description = "VPC and subnet configuration"
  type = object({
    vpc_cidr            = string
    availability_zones  = list(string)
    public_subnet_cidrs = list(string)
  })
}

variable "compute_config" {
  description = "EC2 instance configuration"
  type = object({
    instance_type               = string
    instance_count              = number
    allowed_ssh_cidrs           = list(string)
    user_data                   = optional(string)
    associate_public_ip_address = bool
    instance_name_prefix        = string
    tags                        = map(string)
  })
}

variable "ami_config" {
  description = "AMI configuration"
  type = object({
    id          = optional(string)
    most_recent = bool
    owners      = list(string)
    filters = list(object({
      name   = string
      values = list(string)
    }))
  })
}

variable "security_group_config" {
  description = "Security group configuration"
  type = object({
    name_prefix             = string
    name                    = string
    description             = string
    ssh_port                = number
    ssh_protocol            = string
    ssh_ingress_description = string
    app_ingress_rules = list(object({
      description = string
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))
    egress_rules = list(object({
      description = string
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))
  })
}

variable "storage_config" {
  description = "EBS and KMS configuration"
  type = object({
    kms_key_alias = string
    volume_size   = number
    volume_type   = string
    device_name   = string
  })
}
