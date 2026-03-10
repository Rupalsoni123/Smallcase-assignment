# Data source to get current AWS account ID and region
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# KMS key for EBS encryption
resource "aws_kms_key" "smallcase_kms" {
  description             = "KMS key for EBS volume encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow EC2 to use the key"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
          "kms:CreateGrant",
          "kms:DescribeKey"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "kms:ViaService" = "ec2.${data.aws_region.current.name}.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "${var.environment}-kms-ebs"
    Environment = var.environment
  }
}

# KMS key alias for easy reference
resource "aws_kms_alias" "smallcase_kms_alias" {
  name          = var.storage_config.kms_key_alias
  target_key_id = aws_kms_key.smallcase_kms.key_id
}

# Encrypted EBS volume
resource "aws_ebs_volume" "smallcase_ebs" {
  availability_zone = var.availability_zone
  size              = var.storage_config.volume_size
  type              = var.storage_config.volume_type
  encrypted         = true
  kms_key_id        = aws_kms_key.smallcase_kms.arn

  tags = {
    Name        = "${var.environment}-ebs-encrypted"
    Environment = var.environment
  }
}

# Attach EBS volume to EC2 instance
resource "aws_volume_attachment" "smallcase_ebs_attach" {
  device_name = var.storage_config.device_name
  volume_id   = aws_ebs_volume.smallcase_ebs.id
  instance_id = var.instance_id
}
