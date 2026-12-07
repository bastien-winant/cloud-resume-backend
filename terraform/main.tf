provider "aws" {
  profile = var.environment
  region  = var.aws_region

  default_tags {
    tags = var.tags
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

module "transform_lambda" {
  source = "./modules/transform_lambda"

  aws_region                = var.aws_region
  environment               = var.environment
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  account_id                = data.aws_caller_identity.current.account_id
  function_name             = var.visit_transform_function_name
}

module "s3_bucket" {
  source = "./modules/s3_bucket"

  aws_region  = var.aws_region
  environment = var.environment
  bucket_name = "${var.name_prefix}-${var.bucket_name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}-an"
}

module "glue_table" {
  source = "./modules/glue"

  database_name = var.name_prefix
  table_name    = var.schema_table_name
  bucket_name   = var.bucket_name
}

module "stream" {
  source = "./modules/stream"

  aws_region                = var.aws_region
  environment               = var.environment
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  account_id                = data.aws_caller_identity.current.account_id
  transform_lambda_arn      = module.transform_lambda.arn
  bucket_arn                = module.s3_bucket.arn
  stream_name               = var.visit_stream_name
  database_name             = var.name_prefix
  table_name                = var.schema_table_name
}

module "metrics_table" {
  source     = "./modules/dynamodb"
  table_name = var.metrics_table_name
}

module "upload_lambda" {
  source = "./modules/upload_lambda"

  aws_region                = var.aws_region
  environment               = var.environment
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  account_id                = data.aws_caller_identity.current.account_id
  function_name             = var.visit_upload_function_name
  stream_arn                = module.stream.arn
  table_arn                 = module.metrics_table.arn
}

module "api" {
  source = "./modules/api"

  aws_region                = var.aws_region
  environment               = var.environment
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  account_id                = data.aws_caller_identity.current.account_id
  api_name                  = var.api_name
  upload_invoke_arn         = module.upload_lambda.invoke_arn
  upload_name               = module.upload_lambda.name
}