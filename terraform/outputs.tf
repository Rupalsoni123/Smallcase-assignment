# Root Terraform Outputs
# Export important resource information for external use

# Networking Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.networking.internet_gateway_id
}

# Compute Outputs
output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = module.compute.instance_ids
}

output "instance_public_ips" {
  description = "List of public IP addresses for EC2 instances"
  value       = module.compute.public_ips
}

output "security_group_id" {
  description = "ID of the security group for EC2 instances"
  value       = module.compute.security_group_id
}

# Storage Outputs
output "kms_key_id" {
  description = "ID of the KMS key for EBS encryption"
  value       = module.storage.kms_key_id
}

output "kms_key_arn" {
  description = "ARN of the KMS key for EBS encryption"
  value       = module.storage.kms_key_arn
}

output "ebs_volume_id" {
  description = "ID of the EBS volume"
  value       = module.storage.volume_id
}

# Connection Information
output "ssh_connection_command" {
  description = "SSH command to connect to the EC2 instance"
  value       = length(module.compute.public_ips) > 0 ? "ssh -i <your-key.pem> ec2-user@${module.compute.public_ips[0]}" : "No instances created"
}

output "api_endpoint" {
  description = "API endpoint URL for the application"
  value       = length(module.compute.public_ips) > 0 ? "http://${module.compute.public_ips[0]}:8081/api/v1" : "No instances created"
}
