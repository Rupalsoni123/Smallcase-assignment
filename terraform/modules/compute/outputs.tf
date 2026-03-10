output "instance_ids" {
  description = "List of EC2 instance IDs"
  value       = aws_instance.smallcase_ec2[*].id
}

output "public_ips" {
  description = "List of public IP addresses"
  value       = aws_instance.smallcase_ec2[*].public_ip
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.smallcase_sg.id
}
