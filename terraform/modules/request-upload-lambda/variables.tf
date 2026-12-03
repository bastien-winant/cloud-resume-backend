variable "account_id" {
  description = "ID of the account under which the resources will be deployed"
  type        = string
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
}

variable "tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
}

variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
}

variable "stream_arn" {
  description = "ARN of the Firehose data stream"
  type        = string
}

variable "table_arn" {
  description = "ARN of the DynamDB table"
  type        = string
}