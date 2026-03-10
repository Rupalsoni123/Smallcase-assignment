# Root Terraform Configuration
# This file orchestrates the infrastructure by calling the networking, compute, and storage modules

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_config.region

  default_tags {
    tags = {
      Environment = var.aws_config.environment
      ManagedBy   = "Terraform"
      Project     = "smallcase-devops"
    }
  }
}

# Networking Module
module "networking" {
  source = "./modules/networking"

  network_config = var.network_config
  environment    = var.aws_config.environment
}

# Compute Module
module "compute" {
  source = "./modules/compute"

  compute_config = var.compute_config

  vpc_id      = module.networking.vpc_id
  subnet_id   = module.networking.public_subnet_ids[0]
  environment = var.aws_config.environment

  associate_public_ip_address = var.compute_config.associate_public_ip_address
  instance_name_prefix        = var.compute_config.instance_name_prefix
  tags                        = var.compute_config.tags

  ami_config            = var.ami_config
  security_group_config = var.security_group_config
}

# Storage Module
module "storage" {
  source = "./modules/storage"

  storage_config = var.storage_config

  instance_id       = module.compute.instance_ids[0]
  availability_zone = var.network_config.availability_zones[0]
  environment       = var.aws_config.environment

  depends_on = [module.compute]
}
