locals {
  stream = "${var.project_name}-request-event-stream"
}

resource "aws_cloudwatch_log_group" "stream_log_group" {
  name              = "/aws/kinesisfirehose/${local.stream}"
  retention_in_days = 14

  tags = {
    Environment = var.environment
    Application = var.project_name
  }
}

resource "aws_cloudwatch_log_stream" "log_stream" {
  name           = "DestinationDelivery"
  log_group_name = aws_cloudwatch_log_group.stream_log_group.name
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

resource "aws_iam_role" "stream_role" {
  name_prefix        = local.stream
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

data "aws_iam_policy_document" "stream_policy_document" {
  statement {
    effect    = "Allow"
    resources = ["${aws_cloudwatch_log_group.stream_log_group.arn}:*"]
    actions   = ["logs:PutLogEvents"]
  }

  statement {
    effect    = "Allow"
    resources = ["${aws_s3_bucket.bucket.arn}/*"]
    actions   = ["s3:PutObject"]
  }

  statement {
    effect    = "Allow"
    resources = ["${aws_lambda_function.transform_lambda.arn}:$LATEST"]
    actions   = ["lambda:InvokeFunction"]
  }

  statement {
    effect    = "Allow"
    resources = ["*"]
    actions   = ["glue:GetTableVersions"]
  }
}

resource "aws_iam_role_policy" "stream_policy" {
  name_prefix = local.stream
  role        = aws_iam_role.stream_role.id
  policy      = data.aws_iam_policy_document.stream_policy_document.json
}

resource "aws_kinesis_firehose_delivery_stream" "stream" {
  name        = local.stream
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn   = aws_iam_role.stream_role.arn
    bucket_arn = aws_s3_bucket.bucket.arn

    buffering_size = 128

    processing_configuration {
      enabled = true

      processors {
        type = "Lambda"

        parameters {
          parameter_name  = "LambdaArn"
          parameter_value = "${aws_lambda_function.transform_lambda.arn}:$LATEST"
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
        database_name = aws_glue_catalog_table.table.database_name
        role_arn      = aws_iam_role.stream_role.arn
        table_name    = aws_glue_catalog_table.table.name
      }
    }

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.stream_log_group.name
      log_stream_name = aws_cloudwatch_log_stream.log_stream.name
    }
  }
}