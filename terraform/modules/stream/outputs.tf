output "arn" {
  description = "ARN of the Firehose data stream"
  value       = aws_kinesis_firehose_delivery_stream.stream.arn
}