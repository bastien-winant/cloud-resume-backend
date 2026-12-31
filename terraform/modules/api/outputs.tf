output "upload_endpoint" {
  description = "API endpoint for uploading a visit log"
  value       = "${aws_apigatewayv2_api.api.api_endpoint}/visit"
}

output "get_endpoint" {
  description = "API endpoint for retrieving the visit count"
  value       = "${aws_apigatewayv2_api.api.api_endpoint}/visit"
}