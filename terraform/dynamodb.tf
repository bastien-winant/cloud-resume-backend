locals {
  request_events  = "${var.project_name}-request-events"
  request_metrics = "${var.project_name}-request-metrics"
}

resource "aws_dynamodb_table" "request_events" {
  name         = local.request_events
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "requestId"

  attribute {
    name = "requestId"
    type = "S"
  }

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

resource "aws_dynamodb_table" "request_metrics" {
  name         = local.request_metrics
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "Metric"

  attribute {
    name = "Metric"
    type = "S"
  }

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}