output "kms_key_id" {
  description = "ID of the KMS key"
  value       = aws_kms_key.smallcase_kms.key_id
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.smallcase_kms.arn
}

output "volume_id" {
  description = "ID of the EBS volume"
  value       = aws_ebs_volume.smallcase_ebs.id
}
