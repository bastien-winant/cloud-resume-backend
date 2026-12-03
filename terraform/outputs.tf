# output "post_endpoint" {
#   description = "Request event logging API endpoint."
#   value       = "${aws_apigatewayv2_api.api.api_endpoint}/request-event"
# }

# output "count_endpoint" {
#   description = "Request count updating API endpoint."
#   value       = "${aws_apigatewayv2_api.api.api_endpoint}/request-event/count"
# }

# output "stream_arn" {
#   description = "Data Firehose stream ARN"
#   value       = aws_kinesis_firehose_delivery_stream.stream.arn
# }

# output "bucket_arn" {
#   description = "Request event S3 bucket ARN"
#   value       = aws_s3_bucket.bucket.arn
# }

# output "metric_table_arn" {
#   description = "Request metrics DynamoDB table ARN."
#   value       = aws_dynamodb_table.request_metrics.arn
# }

# output "request_table_arn" {
#   description = "Request events DynamoDB table ARN."
#   value       = aws_dynamodb_table.request_events.arn
# }