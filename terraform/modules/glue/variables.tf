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

variable "catalog_table_name" {
  description = "Name of the Glue catalog table for request events"
  type        = string
}

variable "bucket_id" {
  description = "Name of the bucket containing the underlying data for the table"
  type        = string
}