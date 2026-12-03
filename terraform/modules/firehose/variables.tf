variable "account_id" {
  description = "ID of the account under which the resources will be deployed"
  type        = string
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

variable "database_name" {
  description = "Name of the Glue catalog database"
  type        = string
}

variable "table_name" {
  description = "Name of the Glue catalog table"
  type        = string
}