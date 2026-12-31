resource "aws_cloudwatch_log_group" "access_log_group" {
  name              = "/aws/apigateway/${var.api_name}"
  retention_in_days = var.cloudwatch_retention_days
}

resource "aws_apigatewayv2_api" "api" {
  name          = var.api_name
  protocol_type = "HTTP"
  description   = "API for logging, retrieving and tracking website visits"

  cors_configuration {
    allow_credentials = false
    allow_methods     = ["GET", "POST"]
    allow_origins     = ["*"]
  }

  ip_address_type = "dualstack"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.api.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.access_log_group.arn
    format          = "$context.identity.sourceIp - - [$context.requestTime] \"$context.httpMethod $context.routeKey $context.protocol\" $context.status $context.responseLength $context.requestId $context.extendedRequestId"
  }

  default_route_settings {
    data_trace_enabled       = true
    detailed_metrics_enabled = true
    logging_level            = "INFO"
    throttling_burst_limit   = 100
    throttling_rate_limit    = 2000
  }
}

resource "aws_apigatewayv2_integration" "upload_visit" {
  api_id                 = aws_apigatewayv2_api.api.id
  integration_type       = "AWS_PROXY"
  description            = "Calls Lambda function that puts visit data to firehose"
  integration_method     = "POST"
  integration_uri        = var.upload_invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "upload_visit" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "POST /visit"
  target    = "integrations/${aws_apigatewayv2_integration.upload_visit.id}"
}

resource "aws_apigatewayv2_integration" "get_visit" {
  api_id                 = aws_apigatewayv2_api.api.id
  integration_type       = "AWS_PROXY"
  description            = "Calls Lambda function that retrieves the visit count"
  integration_method     = "POST"
  integration_uri        = var.get_invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "get_visit" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "GET /visit"
  target    = "integrations/${aws_apigatewayv2_integration.get_visit.id}"
}

resource "aws_lambda_permission" "lambda_permission" {
  action        = "lambda:InvokeFunction"
  function_name = var.upload_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api.execution_arn}/*"
}

resource "aws_lambda_permission" "get_lambda_permission" {
  action        = "lambda:InvokeFunction"
  function_name = var.get_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api.execution_arn}/*"
}