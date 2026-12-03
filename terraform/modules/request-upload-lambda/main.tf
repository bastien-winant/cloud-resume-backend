locals {
  function_name = "${var.name_prefix}-api-request-upload"
  script_path   = "${path.root}/../src/cloud_resume_backend/scripts/UploadRequestRecord.py"
}

resource "aws_cloudwatch_log_group" "upload" {
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = var.cloudwatch_retention_days

  tags = merge(var.tags, {
    FunctionName = local.function_name
  })
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
  }
}

# IAM role for Lambda to assume
resource "aws_iam_role" "role" {
  name_prefix          = local.function_name
  assume_role_policy   = data.aws_iam_policy_document.assume_role.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "policy_document" {
  # permission to write to the Cloudwatch log group
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.upload.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }

  statement {
    effect    = "Allow"
    resources = [var.stream_arn]
    actions   = ["firehose:PutRecord"]
  }

  statement {
    effect    = "Allow"
    resources = [var.table_arn]
    actions   = ["dynamodb:UpdateItem"]
  }
}

resource "aws_iam_role_policy" "policy" {
  name_prefix = local.function_name
  role        = aws_iam_role.role.id
  policy      = data.aws_iam_policy_document.policy_document.json
}

data "archive_file" "upload" {
  type        = "zip"
  source_file = local.script_path
  output_path = replace(local.script_path, "py", "zip")
}

resource "aws_lambda_function" "transform" {
  filename      = data.archive_file.upload.output_path
  function_name = local.function_name
  role          = aws_iam_role.role.arn
  handler       = "UploadRequestRecord.lambda_handler"
  code_sha256   = data.archive_file.upload.output_base64sha256

  runtime       = "python3.14"
  architectures = ["arm64"]

  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
    log_group             = aws_cloudwatch_log_group.upload.name
  }

  environment {
    variables = {
      ENVIRONMENT = var.environment
      LOG_LEVEL   = "info"
    }
  }

  depends_on = [aws_cloudwatch_log_group.upload]
}