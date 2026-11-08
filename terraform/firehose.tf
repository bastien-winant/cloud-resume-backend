locals {
  request_event_stream = "${var.project_name}-request-event-stream"
}

resource "aws_cloudwatch_log_group" "request_event_stream_cloudwatch_log_group" {
  name              = "/aws/kinesisfirehose/${local.request_event_stream}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "request_event_stream_role" {
  name_prefix        = local.request_event_stream
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

data "aws_iam_policy_document" "request_event_stream_policy_document" {
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.request_event_stream_cloudwatch_log_group.arn}:*"]

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
  }

  statement {
    effect    = "Allow"
    resources = ["${aws_s3_bucket.request_events_bucket.arn}/*"]
    actions   = ["s3:PutObject"]
  }

  statement {
    effect    = "Allow"
    resources = ["${aws_lambda_function.request_event_fh_transform_lambda.arn}:$LATEST"]
    actions   = ["lambda:InvokeFunction"]
  }
}

resource "aws_iam_role_policy" "request_event_stream_policy" {
  name_prefix = local.request_event_stream
  role        = aws_iam_role.request_event_stream_role.id
  policy      = data.aws_iam_policy_document.request_event_stream_policy_document.json
}

resource "aws_kinesis_firehose_delivery_stream" "request_event_stream" {
  name        = local.request_event_stream
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn   = aws_iam_role.request_event_stream_role.arn
    bucket_arn = aws_s3_bucket.request_events_bucket.arn

    processing_configuration {
      enabled = true

      processors {
        type = "Lambda"

        parameters {
          parameter_name  = "LambdaArn"
          parameter_value = "${aws_lambda_function.request_event_fh_transform_lambda.arn}:$LATEST"
        }
      }
    }

    prefix              = "logs/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
    error_output_prefix = "errors/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/!{firehose:error-output-type}/"
  }
}