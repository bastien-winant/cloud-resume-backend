locals {
  request_event_table   = "${var.project_name}-request-events"
  request_metrics_table = "${var.project_name}-request-metrics"
}

resource "aws_dynamodb_table" "request_events_table" {
  name         = local.request_event_table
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

resource "aws_dynamodb_table" "request_metrics_table" {
  name         = local.request_metrics_table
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