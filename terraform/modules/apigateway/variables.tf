variable "account_id" {
  description = "ID of the account under which the resources will be deployed"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for S3 bucket name (must be globally unique)"
  type        = string
}

variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
}

variable "upload_function_arn" {
  description = "ARN of the request upload Lambda function"
  type        = string
}

variable "upload_function_invoke_arn" {
  description = "Invoke ARN of the request upload Lambda function"
  type        = string
}

variable "count_function_arn" {
  description = "ARN of the request count Lambda function"
  type        = string
}

variable "count_function_invoke_arn" {
  description = "Invoke ARN of the request upload Lambda function"
  type        = string
}