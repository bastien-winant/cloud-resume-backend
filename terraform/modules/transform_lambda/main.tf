locals {
  layer_dir  = "${path.root}/../src/cloud_resume_backend/layers/requests"
  script_dir = "${path.root}/../src/cloud_resume_backend/scripts/transform_request_record"
}

resource "aws_cloudwatch_log_group" "log_group" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.cloudwatch_retention_days

  tags = merge(var.tags, {
    FunctionName = var.function_name
  })
}

# IAM role for Lambda execution
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
  }
}

resource "aws_iam_role" "role" {
  name_prefix          = var.function_name
  assume_role_policy   = data.aws_iam_policy_document.assume_role.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "policy_document" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["${aws_cloudwatch_log_group.log_group.arn}:*"]
  }
}

resource "aws_iam_role_policy" "policy" {
  role   = aws_iam_role.role.id
  policy = data.aws_iam_policy_document.policy_document.json
}

# Package the Layer function code
data "archive_file" "layer" {
  type        = "zip"
  source_dir  = local.layer_dir
  output_path = "${local.layer_dir}.zip"
}

resource "aws_lambda_layer_version" "layer" {
  filename         = data.archive_file.layer.output_path
  layer_name       = "requests_python314-TEST"
  source_code_hash = filebase64sha256(data.archive_file.layer.output_path)
  skip_destroy     = true

  compatible_runtimes      = ["python3.14"]
  compatible_architectures = ["arm64"]
}

# Package the Lambda function code
data "archive_file" "function" {
  type        = "zip"
  source_file = "${local.script_dir}/index.py"
  output_path = "${local.script_dir}/function.zip"
}

# Lambda function
resource "aws_lambda_function" "transform" {
  filename      = data.archive_file.function.output_path
  function_name = var.function_name
  role          = aws_iam_role.role.arn
  handler       = "index.lambda_handler"
  code_sha256   = data.archive_file.function.output_base64sha256

  runtime = "python3.14"
  timeout = 60

  # Advanced logging configuration
  logging_config {
    log_format            = "JSON"
    application_log_level = "INFO"
    system_log_level      = "WARN"
    log_group             = aws_cloudwatch_log_group.log_group.name
  }

  layers = [aws_lambda_layer_version.layer.arn]

  # Ensure log group exists before function
  depends_on = [
    aws_cloudwatch_log_group.log_group,
    aws_lambda_layer_version.layer
  ]
}