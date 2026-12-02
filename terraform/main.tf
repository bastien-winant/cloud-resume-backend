provider "aws" {
  profile = var.environment
  region  = var.aws_region

  default_tags {
    tags = var.tags
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
}

module "s3" {
  source = "./modules/s3"

  account_id  = local.account_id
  aws_region  = var.aws_region
  environment = var.environment
  name_prefix = var.name_prefix
  tags        = var.tags
  bucket_name = var.bucket_name
}