locals {
  function_name = "${var.name_prefix}-api-request-transform"
  layer_path = "${path.root}/../src/cloud_resume_backend/layers/requests"
  script_path = "${path.root}/../src/cloud_resume_backend/scripts/TransformRequestRecord.py"
}

resource "aws_cloudwatch_log_group" "transform" {
  name              = "/aws/lambda/${local.function_name}"
  retention_in_days = var.cloudwatch_retention_days

  tags = merge(var.tags, {
    FunctionName = local.function_name
  })
}

data "aws_iam_policy_document" "lambda_assume_role" {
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
resource "aws_iam_role" "lambda_role" {
  name_prefix          = local.function_name
  assume_role_policy   = data.aws_iam_policy_document.lambda_assume_role.json
  max_session_duration = 3600
  tags                 = var.tags
}

data "aws_iam_policy_document" "lambda_policy_document" {
  # permission to write to the Cloudwatch log group
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.transform.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }
}

resource "aws_iam_role_policy" "lambda_policy" {
  name_prefix = local.function_name
  role        = aws_iam_role.lambda_role.id
  policy      = data.aws_iam_policy_document.lambda_policy_document.json
}

data "archive_file" "requests" {
  type        = "zip"
  source_dir  = local.layer_path
  output_path = "${local.layer_path}.zip"
}

resource "aws_lambda_layer_version" "requests" {
  filename                 = data.archive_file.requests.output_path
  layer_name               = "python314-requests-TEST"
  description              = "requests dependency for Lambda functions"
  compatible_runtimes      = ["python3.14"]
  compatible_architectures = ["x86_64", "arm64"]
  source_code_hash         = filebase64sha256(data.archive_file.requests.output_path)
}

data "archive_file" "transform" {
  type        = "zip"
  source_file = local.script_path
  output_path = replace(local.script_path, "py", "zip")
}

resource "aws_lambda_function" "transform" {
  filename      = data.archive_file.transform.output_path
  function_name = local.function_name
  role          = aws_iam_role.lambda_role.arn
  handler       = "TransformRequestRecord.lambda_handler"
  code_sha256   = data.archive_file.transform.output_base64sha256

  runtime       = "python3.14"
  architectures = ["arm64"]
  timeout       = 60

  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
    log_group             = aws_cloudwatch_log_group.transform.name
  }

  environment {
    variables = {
      ENVIRONMENT = var.environment
      LOG_LEVEL   = "info"
    }
  }

  layers = [ aws_lambda_layer_version.requests.arn ]
  depends_on = [ aws_cloudwatch_log_group.transform, aws_lambda_layer_version.requests ]
}