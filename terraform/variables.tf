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

variable "name_prefix" {
  description = "Name prefix for project resources."
  type        = string
  default     = "cloud-resume"
}

variable "bucket_name" {
  description = "Name for S3 bucket name"
  type        = string
  default     = "request-logs"
}

variable "upload_function_name" {
  description = "Name of the Lambda upload function."
  type        = string
  default     = "cloud-resume-request-upload"
}

variable "transform_function_name" {
  description = "Name of the Lambda upload function."
  type        = string
  default     = "cloud-resume-request-transform"
}

variable "count_function_name" {
  description = "Name of the Lambda upload function."
  type        = string
  default     = "cloud-resume-request-count"
}

variable "request_stream_name" {
  description = "Name of the Data Firehose stream."
  type        = string
  default     = "cloud-resume-request-stream"
}

variable "api_name" {
  description = "Name of the Lambda upload function."
  type        = string
  default     = "cloud-resume-request-api"
}

variable "metrics_table_name" {
  description = "Name of the DynamoDB table tracking request metrics"
  type        = string
  default     = "cloud-resume-request-metrics"
}