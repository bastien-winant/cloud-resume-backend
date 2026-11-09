locals {
  api = "${var.project_name}-request-events"
}

data "aws_iam_policy_document" "api_gateway_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["apigateway.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "api_role" {
  name_prefix        = local.api
  assume_role_policy = data.aws_iam_policy_document.api_gateway_assume_role.json
}

resource "aws_cloudwatch_log_group" "api_log_group" {
  name              = "/aws/apigateway/${local.api}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

data "aws_iam_policy_document" "api_policy_document" {
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.api_log_group.arn}:*"]
    actions = [
      "logs:CreateLogDelivery",
      "logs:UpdateLogDelivery",
      "logs:PutResourcePolicy",
      # "logs:DescribeResourcePolicies"
    ]
  }

  statement {
    effect = "Allow"
    resources = [
      aws_lambda_function.upload_lambda.arn,
      aws_lambda_function.count_lambda.arn,
    ]
    actions = ["lambda:InvokeFunction"]
  }
}

resource "aws_iam_role_policy" "api_policy" {
  name_prefix = local.api
  role        = aws_iam_role.api_role.id
  policy      = data.aws_iam_policy_document.api_policy_document.json
}

resource "aws_apigatewayv2_api" "api" {
  name          = local.api
  protocol_type = "HTTP"

  cors_configuration {
    allow_methods = ["POST", "GET"]
    allow_origins = ["*"]
  }

  ip_address_type = "dualstack"

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

resource "aws_apigatewayv2_stage" "api_stage" {
  api_id      = aws_apigatewayv2_api.api.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_log_group.arn
    format          = "{ 'requestId':'$context.requestId', 'ip': '$context.identity.sourceIp', 'requestTime':'$context.requestTime', 'httpMethod':'$context.httpMethod','routeKey':'$context.routeKey', 'status':'$context.status','protocol':'$context.protocol', 'responseLength':'$context.responseLength', 'extendedRequestId': '$context.extendedRequestId' }"
  }

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

resource "aws_apigatewayv2_integration" "upload" {
  api_id                 = aws_apigatewayv2_api.api.id
  integration_type       = "AWS_PROXY"
  credentials_arn        = aws_iam_role.api_role.arn
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.upload_lambda.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "upload" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "POST /request-event"
  target    = "integrations/${aws_apigatewayv2_integration.upload.id}"
}

resource "aws_apigatewayv2_integration" "count" {
  api_id                 = aws_apigatewayv2_api.api.id
  integration_type       = "AWS_PROXY"
  credentials_arn        = aws_iam_role.api_role.arn
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.count_lambda.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "count" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "GET /request-event/count"
  target    = "integrations/${aws_apigatewayv2_integration.count.id}"
}