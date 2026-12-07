variable "database_name" {
  description = "Name of the Glue Catalog database."
  type        = string
}

variable "table_name" {
  description = "Name of the Glue Catalog table."
  type        = string
}

variable "bucket_name" {
  description = "Name of the source data S3 bucket."
  type        = string
}