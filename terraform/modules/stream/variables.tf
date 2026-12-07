variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  type        = string
  description = "Deployment environment name"
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
  default     = 14
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    Project   = "Cloud Resume Challenge"
    ManagedBy = "Terraform"
  }
}

variable "account_id" {
  description = "Account ID under which to deploy resources."
  type        = string
}

variable "transform_lambda_arn" {
  description = "ARN of the upload Lambda function."
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket."
  type        = string
}

variable "stream_name" {
  description = "Name of the Data Firehose stream."
  type        = string
}

variable "database_name" {
  description = "Name of the Glue Catalog database."
  type        = string
}

variable "table_name" {
  description = "Name of the Glue Catalog table."
  type        = string
}