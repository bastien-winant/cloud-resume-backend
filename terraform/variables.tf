variable "project_name" {
  description = "Overall project name"
  default     = "cloud-resume"
}

variable "project_region" {
  description = "Deployment region name"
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