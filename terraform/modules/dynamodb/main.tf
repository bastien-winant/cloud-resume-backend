resource "aws_dynamodb_table" "metrics" {
  name         = var.table_name
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "Metric"

  attribute {
    name = "Metric"
    type = "S"
  }
}