locals {
  request_event_firehose_put_function       = "${var.project_name}-firehose-put"
  request_event_firehose_transform_function = "${var.project_name}-firehose-transform"
  request_count_dynamodb_put_function       = "${var.project_name}-dynamodb-put"
  request_count_dynamodb_get_function       = "${var.project_name}-dynamodb-get"
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# API REQUEST EVENT UPLOAD TO FIREHOSE
# Creates a cloudwatch group for storing logs
resource "aws_cloudwatch_log_group" "request_event_fh_put_cloudwatch_log_group" {
  name              = "/aws/lambda/${local.request_event_firehose_put_function}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

# Creates an IAM role for function execution
resource "aws_iam_role" "request_event_fh_put_lambda_role" {
  name_prefix        = local.request_event_firehose_put_function
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# Defines permissions required for the function to run
data "aws_iam_policy_document" "request_event_fh_put_lambda_policy_document" {
  # permission to write the the Cloudwatch group
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.request_event_fh_put_cloudwatch_log_group.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }

  # permission to send data to the Firehose stream
  statement {
    effect    = "Allow"
    resources = [aws_kinesis_firehose_delivery_stream.request_event_stream.arn]
    actions   = ["firehose:PutRecord"]
  }
}

# Attaches the policy document to the function role
resource "aws_iam_role_policy" "request_event_fh_put_lambda_policy" {
  name_prefix = local.request_event_firehose_put_function
  role        = aws_iam_role.request_event_fh_put_lambda_role.id
  policy      = data.aws_iam_policy_document.request_event_fh_put_lambda_policy_document.json
}

# Packages the Lambda function code
data "archive_file" "request_event_fh_put_lambda_file" {
  type        = "zip"
  source_file = "../src/cloud_resume_backend/api_event_firehose_upload/index.py"
  output_path = "../src/cloud_resume_backend/api_event_firehose_upload/function.zip"
}

# Defines the lambda function
resource "aws_lambda_function" "request_event_fh_put_lambda" {
  filename      = data.archive_file.request_event_fh_put_lambda_file.output_path
  function_name = local.request_event_firehose_put_function
  role          = aws_iam_role.request_event_fh_put_lambda_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.14"

  # Advanced logging configuration
  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
  }

  layers = [
    aws_lambda_layer_version.firehose_config.arn,
    aws_lambda_layer_version.firehose_client.arn
  ]

  # Ensure log group exists before function
  depends_on = [
    aws_cloudwatch_log_group.request_event_fh_put_cloudwatch_log_group
  ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

# TRANSFORM FIREHOSE RECORDS
# Creates a cloudwatch group for storing logs
resource "aws_cloudwatch_log_group" "request_event_fh_transform_cloudwatch_log_group" {
  name              = "/aws/lambda/${local.request_event_firehose_transform_function}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

# Creates an IAM role for function execution
resource "aws_iam_role" "request_event_fh_transform_lambda_role" {
  name_prefix        = local.request_event_firehose_transform_function
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# Defines permissions necessary for the function to run
data "aws_iam_policy_document" "request_event_fh_transform_lambda_policy_document" {
  # permission to write to the Cloudwatch log group
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.request_event_fh_transform_cloudwatch_log_group.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }
}

# Attaches the policy document to the function role
resource "aws_iam_role_policy" "request_event_fh_transform_lambda_policy" {
  name_prefix = local.request_event_firehose_transform_function
  role        = aws_iam_role.request_event_fh_transform_lambda_role.id
  policy      = data.aws_iam_policy_document.request_event_fh_transform_lambda_policy_document.json
}

# Packages the Lambda function code
data "archive_file" "request_event_fh_transform_lambda_file" {
  type        = "zip"
  source_file = "../src/cloud_resume_backend/api_event_firehose_transform/index.py"
  output_path = "../src/cloud_resume_backend/api_event_firehose_transform/function.zip"
}

# Defines the lambda function
resource "aws_lambda_function" "request_event_fh_transform_lambda" {
  filename      = data.archive_file.request_event_fh_transform_lambda_file.output_path
  function_name = local.request_event_firehose_transform_function
  role          = aws_iam_role.request_event_fh_transform_lambda_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.14"
  timeout       = 60

  # Advanced logging configuration
  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
  }

  layers = [aws_lambda_layer_version.ip_geolocation.arn]

  # Ensure log group exists before function
  depends_on = [
    aws_cloudwatch_log_group.request_event_fh_transform_cloudwatch_log_group
  ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}


# UPDATE THE REQUEST COUNT IN DYNAMODB
# Creates a cloudwatch group for storing logs
resource "aws_cloudwatch_log_group" "request_count_dynamodb_put_cloudwatch_log_group" {
  name              = "/aws/lambda/${local.request_count_dynamodb_put_function}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

# Creates an IAM role for function execution
resource "aws_iam_role" "request_count_dynamodb_put_lambda_role" {
  name_prefix        = local.request_count_dynamodb_put_function
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# Defines permissions necessary for the function to run
data "aws_iam_policy_document" "request_count_dynamodb_put_lambda_policy_document" {
  # permission to write to the Cloudwatch log group
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.request_count_dynamodb_put_cloudwatch_log_group.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }

  statement {
    effect = "Allow"
    resources = [ aws_dynamodb_table.request_metrics_table.arn ]

    actions = [ "dynamodb:UpdateItem" ]
  }
}

# Attaches the policy document to the function role
resource "aws_iam_role_policy" "request_count_dynamodb_put_lambda_policy" {
  name_prefix = local.request_count_dynamodb_put_function
  role        = aws_iam_role.request_count_dynamodb_put_lambda_role.id
  policy      = data.aws_iam_policy_document.request_count_dynamodb_put_lambda_policy_document.json
}

# Packages the Lambda function code
data "archive_file" "request_count_dynamodb_put_lambda_file" {
  type        = "zip"
  source_file = "../src/cloud_resume_backend/api_event_count_dynamodb_update/index.py"
  output_path = "../src/cloud_resume_backend/api_event_count_dynamodb_update/function.zip"
}

# Defines the lambda function
resource "aws_lambda_function" "request_count_dynamodb_put_lambda" {
  filename      = data.archive_file.request_count_dynamodb_put_lambda_file.output_path
  function_name = local.request_count_dynamodb_put_function
  role          = aws_iam_role.request_count_dynamodb_put_lambda_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.14"
  timeout       = 60

  # Advanced logging configuration
  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
  }

  # Ensure log group exists before function
  depends_on = [
    aws_cloudwatch_log_group.request_count_dynamodb_put_cloudwatch_log_group
  ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}


# GET THE REQUEST COUNT IN DYNAMODB
# Creates a cloudwatch group for storing logs
resource "aws_cloudwatch_log_group" "request_count_dynamodb_get_cloudwatch_log_group" {
  name              = "/aws/lambda/${local.request_count_dynamodb_get_function}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

# Creates an IAM role for function execution
resource "aws_iam_role" "request_count_dynamodb_get_lambda_role" {
  name_prefix        = local.request_count_dynamodb_get_function
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# Defines permissions necessary for the function to run
data "aws_iam_policy_document" "request_count_dynamodb_get_lambda_policy_document" {
  # permission to write to the Cloudwatch log group
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.request_count_dynamodb_get_cloudwatch_log_group.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }

  statement {
    effect = "Allow"
    resources = [ aws_dynamodb_table.request_metrics_table.arn ]

    actions = [ "dynamodb:GetItem" ]
  }
}

# Attaches the policy document to the function role
resource "aws_iam_role_policy" "request_count_dynamodb_get_lambda_policy" {
  name_prefix = local.request_count_dynamodb_get_function
  role        = aws_iam_role.request_count_dynamodb_get_lambda_role.id
  policy      = data.aws_iam_policy_document.request_count_dynamodb_get_lambda_policy_document.json
}

# Packages the Lambda function code
data "archive_file" "request_count_dynamodb_get_lambda_file" {
  type        = "zip"
  source_file = "../src/cloud_resume_backend/api_event_count_dynamodb_get/index.py"
  output_path = "../src/cloud_resume_backend/api_event_count_dynamodb_get/function.zip"
}

# Defines the lambda function
resource "aws_lambda_function" "request_count_dynamodb_get_lambda" {
  filename      = data.archive_file.request_count_dynamodb_get_lambda_file.output_path
  function_name = local.request_count_dynamodb_get_function
  role          = aws_iam_role.request_count_dynamodb_get_lambda_role.arn
  handler       = "index.lambda_handler"
  runtime       = "python3.14"
  timeout       = 60

  # Advanced logging configuration
  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
  }

  # Ensure log group exists before function
  depends_on = [
    aws_cloudwatch_log_group.request_count_dynamodb_get_cloudwatch_log_group
  ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}