provider "aws" {
  profile = var.environment
  region = var.aws_region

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

  aws_region = var.aws_region
  environment = var.environment
  name_prefix = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags = var.tags
  account_id = local.account_id
}

module "dynamodb" {
  source = "./modules/dynamodb"

  aws_region = var.aws_region
  environment = var.environment
  name_prefix = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags = var.tags
  account_id = local.account_id
}

module "glue" {
  source = "./modules/glue"

  aws_region = var.aws_region
  environment = var.environment
  name_prefix = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags = var.tags
  account_id = local.account_id
  catalog_table_name = var.catalog_table_name
  bucket_id = module.s3.bucket_id
}