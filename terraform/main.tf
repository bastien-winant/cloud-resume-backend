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

module "events_bucket" {
  source = "./modules/s3"

  account_id  = local.account_id
  aws_region  = var.aws_region
  environment = var.environment
  name_prefix = var.name_prefix
  tags        = var.tags
  bucket_name = var.bucket_name
}

module "glue_events_table" {
  source = "./modules/glue"

  account_id         = local.account_id
  environment        = var.environment
  name_prefix        = var.name_prefix
  catalog_table_name = var.catalog_table_name
  bucket_id          = module.events_bucket.id
}

module "transform_lambda" {
  source = "./modules/request-transform-lambda"

  account_id                = local.account_id
  environment               = var.environment
  name_prefix               = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
}

module "events_stream" {
  source = "./modules/firehose"

  account_id                = local.account_id
  name_prefix               = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  bucket_arn                = module.events_bucket.arn
  transform_lambda_arn      = module.transform_lambda.arn
  database_name             = module.glue_events_table.database_name
  table_name                = module.glue_events_table.table_name
}

module "dynamodb_metrics_table" {
  source = "./modules/dynamodb"

  table_name    = "${var.name_prefix}-request-metrics"
  hash_key_name = "requestId"
}

module "upload_lambda" {
  source = "./modules/request-upload-lambda"

  account_id                = local.account_id
  environment               = var.environment
  name_prefix               = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  stream_arn                = module.events_stream.arn
  table_arn                 = module.dynamodb_metrics_table.arn
}

module "count_lambda" {
  source = "./modules/request-count-lambda"

  account_id                = local.account_id
  environment               = var.environment
  name_prefix               = var.name_prefix
  cloudwatch_retention_days = var.cloudwatch_retention_days
  tags                      = var.tags
  table_arn                 = module.dynamodb_metrics_table.arn
}

module "api" {
  source = "./modules/apigateway"

  account_id                 = local.account_id
  name_prefix                = var.name_prefix
  cloudwatch_retention_days  = var.cloudwatch_retention_days
  upload_function_arn        = module.upload_lambda.arn
  upload_function_invoke_arn = module.upload_lambda.invoke_arn
  count_function_arn         = module.count_lambda.arn
  count_function_invoke_arn  = module.count_lambda.invoke_arn
}