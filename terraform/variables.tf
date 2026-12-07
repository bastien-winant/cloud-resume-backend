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
  default     = "visit-logs"
}

variable "visit_upload_function_name" {
  description = "Name of the Lambda function that puts visit records to the Data Firehose stream."
  type        = string
  default     = "cloud-resume-visit-upload"
}

variable "visit_transform_function_name" {
  description = "Name of the Lambda function that transforms Data Firehose stream records."
  type        = string
  default     = "cloud-resume-visit-transform"
}

variable "visit_stream_name" {
  description = "Name of the Data Firehose stream that stores visit data in S3."
  type        = string
  default     = "cloud-resume-visit-stream"
}

variable "api_name" {
  description = "Name of API for tracking website visits."
  type        = string
  default     = "cloud-resume-visit-api"
}

variable "metrics_table_name" {
  description = "Name of the DynamoDB table tracking visit metrics."
  type        = string
  default     = "cloud-resume-visit-metrics"
}

variable "schema_table_name" {
  description = "Name of the Glue Catalog table for visitor record metadata."
  type        = string
  default     = "visits"
}