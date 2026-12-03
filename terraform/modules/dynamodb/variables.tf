variable "table_name" {
  type = string
}

variable "billing_mode" {
  type = string
  default = "PAY_PER_REQUEST"
}

variable "hash_key_name" {
  type = string
}

variable "hash_key_type" {
  type = string
  default = "S"
}