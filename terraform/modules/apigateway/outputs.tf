output "endpoint" {
  description = "Endpoint of the request API"
  value = aws_apigatewayv2_api.api.api_endpoint
}