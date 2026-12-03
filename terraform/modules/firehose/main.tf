locals {
  stream_name = "${var.name_prefix}-request-event-stream"
}

resource "aws_cloudwatch_log_group" "log_group" {
  name              = "/aws/kinesisfirehose/${local.stream_name}"
  retention_in_days = var.cloudwatch_retention_days

  tags = merge(var.tags, {
    FunctionName = local.stream_name
  })
}

resource "aws_cloudwatch_log_stream" "log_stream" {
  name           = "DestinationDelivery"
  log_group_name = aws_cloudwatch_log_group.log_group.name
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.account_id]
    }
  }
}

resource "aws_iam_role" "stream_role" {
  name_prefix        = local.stream_name
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "stream_policy_document" {
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.log_group.arn}:*"]
    actions   = ["logs:PutLogEvents"]
  }

  statement {
    effect    = "Allow"
    resources = ["${var.bucket_arn}/*"]
    actions   = ["s3:PutObject"]
  }

  statement {
    effect    = "Allow"
    resources = ["${var.transform_lambda_arn}:$LATEST"]
    actions   = ["lambda:InvokeFunction"]
  }

  statement {
    effect    = "Allow"
    resources = ["*"]
    actions   = ["glue:GetTableVersions"]
  }
}

resource "aws_iam_role_policy" "stream_policy" {
  name_prefix = local.stream_name
  role        = aws_iam_role.stream_role.id
  policy      = data.aws_iam_policy_document.stream_policy_document.json
}

resource "aws_kinesis_firehose_delivery_stream" "stream" {
  name        = local.stream_name
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn   = aws_iam_role.stream_role.arn
    bucket_arn = var.bucket_arn

    buffering_size = 128

    processing_configuration {
      enabled = true

      processors {
        type = "Lambda"

        parameters {
          parameter_name  = "LambdaArn"
          parameter_value = "${var.transform_lambda_arn}:$LATEST"
        }
      }

      processors {
        type = "AppendDelimiterToRecord"
      }
    }

    prefix              = "logs/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
    error_output_prefix = "errors/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/!{firehose:error-output-type}/"

    data_format_conversion_configuration {
      input_format_configuration {
        deserializer {
          hive_json_ser_de {}
        }
      }

      output_format_configuration {
        serializer {
          parquet_ser_de {}
        }
      }

      schema_configuration {
        database_name = var.database_name
        role_arn      = aws_iam_role.stream_role.arn
        table_name    = var.table_name
      }
    }

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.log_group.name
      log_stream_name = aws_cloudwatch_log_stream.log_stream.name
    }
  }
}