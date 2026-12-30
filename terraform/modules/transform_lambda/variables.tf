variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
}

variable "environment" {
  type        = string
  description = "Deployment environment name"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
}

variable "account_id" {
  description = "Account ID under which to deploy resources."
  type        = string
}

variable "function_name" {
  description = "Name of the Lambda upload function."
  type        = string
}