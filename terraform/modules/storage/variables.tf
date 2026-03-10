variable "storage_config" {
  description = "EBS and KMS configuration"
  type = object({
    kms_key_alias = string
    volume_size   = number
    volume_type   = string
    device_name   = string
  })
}

variable "instance_id" {
  description = "ID of the EC2 instance to attach the volume to"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the EBS volume"
  type        = string
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
}
