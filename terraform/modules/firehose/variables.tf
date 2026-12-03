variable "account_id" {
  description = "ID of the account under which the resources will be deployed"
  type = string
}

variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "eu-central-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "name_prefix" {
  description = "Prefix for S3 bucket name (must be globally unique)"
  type        = string
  default     = "cloud-resume"
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    Project   = "Cloud Resume Challenge"
    ManagedBy = "Terraform"
  }
}

variable "bucket_name" {
  description = "Name of the S3 bucket that stores website visit logs"
  type        = string
}

variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket to which to send the request data"
  type        = number
}

variable "transform_lambda_arn" {
  description = "ARN of the record transformation Lambda function"
  type        = number
}