resource "aws_lambda_layer_version" "ip_geolocation" {
  filename                 = "../src/cloud_resume_backend/utils/ip_geolocation_layer.zip"
  layer_name               = "ip-geolocation"
  description              = "Return geolocation based on input IP address."
  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
  source_code_hash         = filebase64sha256("../src/cloud_resume_backend/utils/ip_geolocation_layer.zip")
}

resource "aws_lambda_layer_version" "firehose_client" {
  filename                 = "../src/cloud_resume_backend/utils/firehose_client_layer.zip"
  layer_name               = "firehose-client"
  description              = "Module for interacting with the Firehose service."
  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
  source_code_hash         = filebase64sha256("../src/cloud_resume_backend/utils/firehose_client_layer.zip")
}

resource "aws_lambda_layer_version" "dynamodb_client" {
  filename                 = "../src/cloud_resume_backend/utils/dynamodb_client_layer.zip"
  layer_name               = "dynamodb-client"
  description              = "Module for interacting with the DynamoDB service."
  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
  source_code_hash         = filebase64sha256("../src/cloud_resume_backend/utils/dynamodb_client_layer.zip")
}

resource "aws_lambda_layer_version" "firehose_config" {
  filename                 = "../src/cloud_resume_backend/config/firehose_config_layer.zip"
  layer_name               = "firehose-config"
  description              = "Defines Firehose stream name and region."
  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
  source_code_hash         = filebase64sha256("../src/cloud_resume_backend/config/firehose_config_layer.zip")
}

resource "aws_lambda_layer_version" "dynamodb_config" {
  filename                 = "../src/cloud_resume_backend/config/dynamodb_config_layer.zip"
  layer_name               = "dynamodb-config"
  description              = "Defines DynamoDB table name and region."
  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
  source_code_hash         = filebase64sha256("../src/cloud_resume_backend/config/dynamodb_config_layer.zip")
}