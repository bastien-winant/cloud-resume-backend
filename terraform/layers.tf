resource "aws_lambda_layer_version" "ip_geolocation" {
  filename                 = "../src/cloud_resume_backend/utils/ip_geolocation_layer.zip"
  layer_name               = "ip-geolocation"
  description              = "Return geolocation based on input IP address."
  compatible_architectures = ["x86_64", "arm64"]
  compatible_runtimes      = ["python3.14"]
  source_code_hash         = filebase64sha256("../src/cloud_resume_backend/utils/ip_geolocation_layer.zip")
}