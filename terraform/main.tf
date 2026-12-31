provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "Cloud Resume"
      ManagedBy   = "Terraform"
      Owner       = "Bastien Winant"
      Environment = var.environment
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

module "transform_lambda" {
  source = "./modules/transform_lambda"

  aws_region                = var.aws_region
  environment               = var.environment
  cloudwatch_retention_days = var.cloudwatch_retention_days
  account_id                = data.aws_caller_identity.current.account_id
  function_name             = var.transform_function_name
}

module "s3_bucket" {
  source = "./modules/s3_bucket"

  environment = var.environment
  bucket_name = "${var.project_name}-${var.bucket_name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}-an"
}

module "glue_table" {
  source = "./modules/glue"

  database_name = var.project_name
  table_name    = var.glue_table_name
  bucket_name   = var.bucket_name
}

module "stream" {
  source = "./modules/stream"

  depends_on = [module.glue_table]

  aws_region                = var.aws_region
  cloudwatch_retention_days = var.cloudwatch_retention_days
  account_id                = data.aws_caller_identity.current.account_id
  transform_lambda_arn      = module.transform_lambda.arn
  bucket_arn                = module.s3_bucket.arn
  stream_name               = var.stream_name
  database_name             = var.project_name
  table_name                = var.glue_table_name
}

resource "aws_dynamodb_table" "metrics" {
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "Metric"

  attribute {
    name = "Metric"
    type = "S"
  }
}

module "upload_lambda" {
  source = "./modules/upload_lambda"

  cloudwatch_retention_days = var.cloudwatch_retention_days
  account_id                = data.aws_caller_identity.current.account_id
  function_name             = var.upload_function_name
  stream_arn                = module.stream.arn
  table_arn                 = aws_dynamodb_table.metrics.arn
}

module "get_lambda" {
  source = "./modules/get_lambda"

  cloudwatch_retention_days = var.cloudwatch_retention_days
  account_id                = data.aws_caller_identity.current.account_id
  function_name             = var.get_function_name
  table_arn                 = aws_dynamodb_table.metrics.arn
}

module "api" {
  source = "./modules/api"

  cloudwatch_retention_days = var.cloudwatch_retention_days
  api_name                  = var.api_name
  upload_invoke_arn         = module.upload_lambda.invoke_arn
  upload_name               = module.upload_lambda.name
  get_invoke_arn            = module.get_lambda.invoke_arn
  get_name                  = module.get_lambda.name
}