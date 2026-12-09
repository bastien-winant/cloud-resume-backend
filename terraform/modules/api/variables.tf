variable "cloudwatch_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
  default     = 14
}

variable "api_name" {
  description = "Name of the Lambda upload function."
  type        = string
}

variable "upload_invoke_arn" {
  description = "Invoke ARN of the upload Lambda function."
  type        = string
}

variable "upload_name" {
  description = "Name of the upload Lambda function."
  type        = string
}