output "id" {
  description = "The name of the bucket"
  value       = aws_s3_bucket.request_events.id
}

output "arn" {
  description = "The ARN of the bucket"
  value       = aws_s3_bucket.request_events.arn
}