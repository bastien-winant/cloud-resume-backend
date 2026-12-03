output "post_endpoint" {
  description = "Request event logging API endpoint."
  value       = "${module.api.endpoint}/request-event"
}

output "count_endpoint" {
  description = "Request count updating API endpoint."
  value       = "${module.api.endpoint}/request-event/count"
}

output "stream_arn" {
  description = "Data Firehose stream ARN"
  value       = module.events_stream.arn
}

output "bucket_arn" {
  description = "Request event S3 bucket ARN"
  value       = module.events_bucket.arn
}

output "metric_table_arn" {
  description = "Request metrics DynamoDB table ARN."
  value       = module.dynamodb_metrics_table.arn
}