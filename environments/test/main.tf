provider "aws" {
  region = var.aws_region
  default_tags {
    tags = local.tags
  }
}
locals {
  tags = {
    Project     = "aws-database-platform"
    Environment = "test"
    ManagedBy   = "Terraform"
  }
}
module "networking" {
  source               = "../../modules/networking"
  name                 = "smp-test"
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = local.tags
}
module "database_kms" {
  source      = "../../modules/kms"
  name        = "smp-test-database"
  description = "Database encryption key for test"
  tags        = local.tags
}
