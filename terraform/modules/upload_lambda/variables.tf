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

variable "function_name" {
  description = "Name of the Lambda upload function."
  type        = string
}

variable "stream_arn" {
  description = "ARN of the Firehose data stream"
  type        = string
}

variable "table_arn" {
  description = "ARN of the DynamoDB metrics table."
  type        = string
}