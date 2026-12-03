# locals {
#   upload    = "${var.project_name}-request-event-upload"
#   transform = "${var.project_name}-request-event-transform"
#   count     = "${var.project_name}-request-event-count"
# }

# data "aws_iam_policy_document" "lambda_assume_role" {
#   statement {
#     effect = "Allow"

#     principals {
#       type        = "Service"
#       identifiers = ["lambda.amazonaws.com"]
#     }

#     actions = ["sts:AssumeRole"]
#   }
# }

# # API REQUEST EVENT UPLOAD TO FIREHOSE
# # Creates a cloudwatch group for storing logs
# resource "aws_cloudwatch_log_group" "upload_lambda_log_group" {
#   name              = "/aws/lambda/${local.upload}"
#   retention_in_days = 14

#   tags = {
#     Environment = var.environment
#     Application = var.project_name
#   }
# }

# # Creates an IAM role for function execution
# resource "aws_iam_role" "upload_lambda_role" {
#   name_prefix        = local.upload
#   assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
# }

# # Defines permissions required for the function to run
# data "aws_iam_policy_document" "upload_lambda_policy_document" {
#   # permission to write the the Cloudwatch group
#   statement {
#     effect    = "Allow"
#     resources = ["${aws_cloudwatch_log_group.upload_lambda_log_group.arn}:*"]

#     actions = [
#       "logs:CreateLogStream",
#       "logs:PutLogEvents"
#     ]
#   }

#   # permission to send data to the Firehose stream
# statement {
#   effect    = "Allow"
#   resources = [aws_kinesis_firehose_delivery_stream.stream.arn]
#   actions   = ["firehose:PutRecord"]
# }

# statement {
#   effect    = "Allow"
#   resources = [aws_dynamodb_table.request_metrics.arn]
#   actions   = ["dynamodb:UpdateItem"]
# }
# }

# # Attaches the policy document to the function role
# resource "aws_iam_role_policy" "upload_lambda_policy" {
#   name_prefix = local.upload
#   role        = aws_iam_role.upload_lambda_role.id
#   policy      = data.aws_iam_policy_document.upload_lambda_policy_document.json
# }

# # Packages the Lambda function code
# data "archive_file" "upload_lambda_file" {
#   type        = "zip"
#   source_file = "../src/cloud_resume_backend/api_event_upload/index.py"
#   output_path = "../src/cloud_resume_backend/api_event_upload/function.zip"
# }

# # Defines the lambda function
# resource "aws_lambda_function" "upload_lambda" {
#   filename      = data.archive_file.upload_lambda_file.output_path
#   function_name = local.upload
#   role          = aws_iam_role.upload_lambda_role.arn
#   handler       = "index.lambda_handler"
#   runtime       = "python3.14"

#   # Advanced logging configuration
#   logging_config {
#     log_format            = "JSON"
#     application_log_level = "INFO"
#     system_log_level      = "WARN"
#   }

#   # Ensure log group exists before function
#   depends_on = [
#     aws_cloudwatch_log_group.upload_lambda_log_group
#   ]

#   tags = {
#     Project     = var.project_name
#     Environment = var.environment
#   }
# }

# # TRANSFORM FIREHOSE RECORDS
# # Creates a cloudwatch group for storing logs
# resource "aws_cloudwatch_log_group" "transform_lambda_log_group" {
#   name              = "/aws/lambda/${local.transform}"
#   retention_in_days = 14

#   tags = {
#     Environment = var.environment
#     Application = var.project_name
#   }
# }

# # Creates an IAM role for function execution
# resource "aws_iam_role" "transform_lambda_role" {
#   name_prefix        = local.transform
#   assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
# }

# # Defines permissions necessary for the function to run
# data "aws_iam_policy_document" "transform_lambda_policy_document" {
# # permission to write to the Cloudwatch log group
# statement {
#   effect    = "Allow"
#   resources = ["${aws_cloudwatch_log_group.transform_lambda_log_group.arn}:*"]

#   actions = [
#     "logs:CreateLogStream",
#     "logs:PutLogEvents"
#   ]
# }
# }

# # Attaches the policy document to the function role
# resource "aws_iam_role_policy" "transform_lambda_policy" {
#   name_prefix = local.transform
#   role        = aws_iam_role.transform_lambda_role.id
#   policy      = data.aws_iam_policy_document.transform_lambda_policy_document.json
# }

# # Packages the Lambda function code
# data "archive_file" "transform_lambda_file" {
#   type        = "zip"
#   source_file = "../src/cloud_resume_backend/api_event_transform/index.py"
#   output_path = "../src/cloud_resume_backend/api_event_transform/function.zip"
# }

# # Defines the lambda function
# resource "aws_lambda_function" "transform_lambda" {
#   filename      = data.archive_file.transform_lambda_file.output_path
#   function_name = local.transform
#   role          = aws_iam_role.transform_lambda_role.arn
#   handler       = "index.lambda_handler"
#   runtime       = "python3.14"
#   timeout       = 60

#   # Advanced logging configuration
#   logging_config {
#     log_format            = "JSON"
#     application_log_level = "INFO"
#     system_log_level      = "WARN"
#   }

#   layers = [aws_lambda_layer_version.ip_geolocation.arn]

#   # Ensure log group exists before function
#   depends_on = [
#     aws_cloudwatch_log_group.transform_lambda_log_group
#   ]

#   tags = {
#     Project     = var.project_name
#     Environment = var.environment
#   }
# }


# # UPDATE THE REQUEST COUNT IN DYNAMODB
# # Creates a cloudwatch group for storing logs
# resource "aws_cloudwatch_log_group" "count_lambda_log_group" {
#   name              = "/aws/lambda/${local.count}"
#   retention_in_days = 14

#   tags = {
#     Environment = var.environment
#     Application = var.project_name
#   }
# }

# # Creates an IAM role for function execution
# resource "aws_iam_role" "count_lambda_role" {
#   name_prefix        = local.count
#   assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
# }

# # Defines permissions necessary for the function to run
# data "aws_iam_policy_document" "count_lambda_policy_document" {
#   # permission to write to the Cloudwatch log group
# statement {
#   effect    = "Allow"
#   resources = ["${aws_cloudwatch_log_group.count_lambda_log_group.arn}:*"]

#   actions = [
#     "logs:CreateLogStream",
#     "logs:PutLogEvents"
#   ]
# }

# statement {
#   effect    = "Allow"
#   resources = [aws_dynamodb_table.request_metrics.arn]
#   actions   = ["dynamodb:GetItem"]
# }
# }

# # Attaches the policy document to the function role
# resource "aws_iam_role_policy" "count_lambda_policy" {
#   name_prefix = local.count
#   role        = aws_iam_role.count_lambda_role.id
#   policy      = data.aws_iam_policy_document.count_lambda_policy_document.json
# }

# # Packages the Lambda function code
# data "archive_file" "count_lambda_file" {
#   type        = "zip"
#   source_file = "../src/cloud_resume_backend/api_event_count/index.py"
#   output_path = "../src/cloud_resume_backend/api_event_count/function.zip"
# }

# # Defines the lambda function
# resource "aws_lambda_function" "count_lambda" {
#   filename      = data.archive_file.count_lambda_file.output_path
#   function_name = local.count
#   role          = aws_iam_role.count_lambda_role.arn
#   handler       = "index.lambda_handler"
#   runtime       = "python3.14"
#   timeout       = 60

#   # Advanced logging configuration
#   logging_config {
#     log_format            = "JSON"
#     application_log_level = "INFO"
#     system_log_level      = "WARN"
#   }

#   # Ensure log group exists before function
#   depends_on = [
#     aws_cloudwatch_log_group.count_lambda_log_group
#   ]

#   tags = {
#     Project     = var.project_name
#     Environment = var.environment
#   }
# }