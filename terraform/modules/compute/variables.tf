variable "compute_config" {
  description = "EC2 instance configuration"
  type = object({
    instance_type     = string
    instance_count    = number
    allowed_ssh_cidrs = list(string)
    user_data         = optional(string)
  })
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for security group"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for instance placement"
  type        = string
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

variable "associate_public_ip_address" {
  description = "Whether to associate a public IP address with the instance"
  type        = bool
}

variable "instance_name_prefix" {
  description = "Prefix for instance name"
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
}
