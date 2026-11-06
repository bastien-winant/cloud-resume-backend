locals {
  resource_name = "${var.name_prefix}-${var.environment}"

  api_event_firehose_stream = "${var.name_prefix}-api-event-firehose-stream"
  api_event_firehose_put_lambda = "${var.name_prefix}-api-event-firehose-put"
  api_event_firehose_transform_lambda = "${var.name_prefix}-api-event-firehose-transform"
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# API GATEWAY
resource "aws_apigatewayv2_api" "http_api" {
  name            = "${var.name_prefix}-http-api"
  protocol_type   = "HTTP"
  region          = var.region
  ip_address_type = "dualstack"

  cors_configuration {
    allow_methods = ["GET", "POST", "PUT"]
  }

  tags = {
    Name        = local.resource_name
    Environment = var.environment
  }
}

resource "aws_apigatewayv2_route" "visitor_event_post" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "POST /visitor-event"
}

resource "aws_apigatewayv2_route" "visitor_event_count_put" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "PUT /visitor-event/count"
}

resource "aws_apigatewayv2_route" "visitor_event_count_get" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "GET /visitor-event/count"
}