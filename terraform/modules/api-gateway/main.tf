data "aws_iam_policy_document" "apigateway_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["apigateway.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
  }
}

resource "aws_iam_role" "apigateway_role" {
  name_prefix          = var.api_name
  assume_role_policy   = data.aws_iam_policy_document.apigateway_assume_role.json
  max_session_duration = 3600
}

resource "aws_cloudwatch_log_group" "apigateway_log_group" {
  name              = "/aws-glue/apigateway/${var.api_name}"
  retention_in_days = var.cloudwatch_retention_days
  tags              = var.tags
}

data "aws_iam_policy_document" "apigateway_policy_document" {
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.apigateway_log_group.arn}:*"]
    actions = [
      "logs:CreateLogDelivery",
      "logs:UpdateLogDelivery",
      "logs:PutResourcePolicy"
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

resource "aws_iam_role_policy" "apigateway_policy" {
  name_prefix = var.api_name
  role        = aws_iam_role.apigateway_role.id
  policy      = data.aws_iam_policy_document.apigateway_policy_document.json
}

resource "aws_apigatewayv2_api" "apigateway" {
  name          = var.api_name
  protocol_type = "HTTP"

  cors_configuration {
    allow_methods = ["POST", "GET"]
    allow_origins = ["*"]
  }

  ip_address_type = "dualstack"
}

resource "aws_apigatewayv2_stage" "apigateway_stage" {
  api_id      = aws_apigatewayv2_api.apigateway.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.apigateway_log_group.arn
    format          = "{ 'requestId':'$context.requestId', 'ip': '$context.identity.sourceIp', 'requestTime':'$context.requestTime', 'httpMethod':'$context.httpMethod','routeKey':'$context.routeKey', 'status':'$context.status','protocol':'$context.protocol', 'responseLength':'$context.responseLength', 'extendedRequestId': '$context.extendedRequestId' }"
  }
}

resource "aws_apigatewayv2_integration" "upload" {
  api_id                 = aws_apigatewayv2_api.apigateway.id
  integration_type       = "AWS_PROXY"
  credentials_arn        = aws_iam_role.apigateway_role.arn
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.upload_lambda.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "upload" {
  api_id    = aws_apigatewayv2_api.apigateway.id
  route_key = "POST /request-event"
  target    = "integrations/${aws_apigatewayv2_integration.upload.id}"
}

resource "aws_apigatewayv2_integration" "count" {
  api_id                 = aws_apigatewayv2_api.apigateway.id
  integration_type       = "AWS_PROXY"
  credentials_arn        = aws_iam_role.apigateway_role.arn
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.count_lambda.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "count" {
  api_id    = aws_apigatewayv2_api.apigateway.id
  route_key = "GET /request-event/count"
  target    = "integrations/${aws_apigatewayv2_integration.count.id}"
}