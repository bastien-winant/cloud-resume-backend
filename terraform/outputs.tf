output "api_event_endpoint_uri" {
  description = "Request event API endpoint URI"
  value       = "${aws_apigatewayv2_api.request_event_api.api_endpoint}/request-event"
}

output "api_event_count_endpoint_uri" {
  description = "Request event count API endpoint URI"
  value       = "${aws_apigatewayv2_api.request_event_api.api_endpoint}/request-event/count"
}