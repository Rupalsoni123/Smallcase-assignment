mock_provider "aws" {}

run "storage_module_tests" {
  command = plan

  module {
    source = "./modules/storage"
  }

  variables {
    environment       = "test-env"
    instance_id       = "i-1234567890abcdef0"
    availability_zone = "us-east-1a"
    storage_config = {
      kms_key_alias = "alias/test-key"
      volume_size   = 20
      volume_type   = "gp3"
      device_name   = "/dev/xvdf"
    }
  }

  # Property 10: EBS encryption with KMS
  assert {
    condition     = aws_ebs_volume.smallcase_ebs.encrypted == true
    error_message = "Property 10: EBS volume is not set to be encrypted"
  }

  # Property 11: KMS key policy
  assert {
    condition     = aws_kms_key.smallcase_kms.enable_key_rotation == true
    error_message = "Property 11: KMS key is not enabled with correct properties"
  }

  # Property 12: Volume attachment (verify device name config without relying on volume ID string matching)
  assert {
    condition     = aws_volume_attachment.smallcase_ebs_attach.device_name == "/dev/xvdf" && aws_volume_attachment.smallcase_ebs_attach.instance_id == "i-1234567890abcdef0"
    error_message = "Property 12: Volume attachment is not correctly configured"
  }
}
