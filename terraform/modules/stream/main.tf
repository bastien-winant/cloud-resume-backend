resource "aws_cloudwatch_log_group" "log_group" {
  name              = "/aws/kinesisfirehose/${var.stream_name}"
  retention_in_days = var.cloudwatch_retention_days
  tags              = var.tags
}

resource "aws_cloudwatch_log_stream" "log_stream" {
  name           = "error-logs"
  log_group_name = aws_cloudwatch_log_group.log_group.name
}

data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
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
  name_prefix          = var.stream_name
  assume_role_policy   = data.aws_iam_policy_document.firehose_assume_role.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "policy_document" {
  statement {
    effect = "Allow"
    actions = [
      "logs:PutLogEvents"
    ]
    resources = ["${aws_cloudwatch_log_group.log_group.arn}:*"]
  }

  statement {
    effect    = "Allow"
    resources = ["${var.transform_lambda_arn}:$LATEST"]
    actions   = ["lambda:InvokeFunction"]
  }

  statement {
    effect    = "Allow"
    resources = ["${var.bucket_arn}/*"]
    actions   = ["s3:PutObject"]
  }

  statement {
    effect = "Allow"
    resources = [
      "*"
      # "arn:aws:glue:${var.aws_region}:${var.account_id}:catalog",
      # "arn:aws:glue:eu-central-1:779518747346:database/cloud-resume"
    ]
    actions = [
      "glue:GetTableVersions"
    ]
  }
}

resource "aws_iam_role_policy" "policy" {
  role   = aws_iam_role.role.id
  policy = data.aws_iam_policy_document.policy_document.json
}

resource "aws_kinesis_firehose_delivery_stream" "stream" {
  name        = var.stream_name
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn       = aws_iam_role.role.arn
    bucket_arn     = var.bucket_arn
    buffering_size = 64

    prefix              = "logs/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
    error_output_prefix = "errors/!{firehose:error-output-type}/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"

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

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.log_group.name
      log_stream_name = aws_cloudwatch_log_stream.log_stream.name
    }

    data_format_conversion_configuration {
      input_format_configuration {
        deserializer {
          hive_json_ser_de {}
        }
      }

      output_format_configuration {
        serializer {
          parquet_ser_de {
            writer_version = "V2"
          }
        }
      }

      schema_configuration {
        database_name = var.database_name
        table_name    = var.table_name
        role_arn      = aws_iam_role.role.arn
      }
    }
  }
}