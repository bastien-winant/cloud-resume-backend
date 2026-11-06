# IP GEOLOCATION MODULE
resource "aws_lambda_layer_version" "ip_geolocation" {
  layer_name  = "${var.name_prefix}-ip-geolocation"
  description = "Dependencies for using the IP address geolocation module."
  region      = var.region
  filename    = "../src/cloud_resume_backend/utils/ip_geolocation_layer.zip"

  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
}

# FIREHOSE CLIENT & CONFIG
resource "aws_lambda_layer_version" "firehose_client" {
  layer_name  = "${var.name_prefix}-firehose-client"
  description = "Dependencies for interacting with the FirehoseClient class."
  region      = var.region
  filename    = "../src/cloud_resume_backend/utils/firehose_client_layer.zip"

  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
}

resource "aws_lambda_layer_version" "firehose_config" {
  layer_name  = "${var.name_prefix}-firehose-config"
  description = "Dependencies for interacting with the DynamoDBClient class."
  region      = var.region
  filename    = "../src/cloud_resume_backend/configs/firehose_config_layer.zip"

  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
}

# DYNAMODB CLIENT & CONFIG
resource "aws_lambda_layer_version" "dynamodb_client" {
  layer_name  = "${var.name_prefix}-dynamodb-client"
  description = "Dependencies for interacting with the DynamoDBClient class."
  region      = var.region
  filename    = "../src/cloud_resume_backend/utils/dynamodb_client_layer.zip"

  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
}

resource "aws_lambda_layer_version" "dynamodb_config" {
  layer_name  = "${var.name_prefix}-dynamodb-config"
  description = "Dependencies for interacting with the DynamoDBClient class."
  region      = var.region
  filename    = "../src/cloud_resume_backend/configs/dynamodb_config_layer.zip"

  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
}