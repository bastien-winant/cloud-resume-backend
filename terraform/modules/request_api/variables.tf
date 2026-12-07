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

variable "account_id" {
  description = "Account ID under which to deploy resources."
  type        = string
}

variable "api_name" {
  description = "Name of the Lambda upload function."
  type        = string
}

variable "upload_invoke_arn" {
  description = "Invoke ARN of the upload Lambda function."
  type        = string
}

variable "upload_invoke_name" {
  description = "Name of the upload Lambda function."
  type        = string
}

# variable "count_invoke_arn" {
#   description = "Invoke ARN of the count Lambda function."
#   type        = string
# }