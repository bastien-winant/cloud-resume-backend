output "arn" {
  description = "The ARN of the table"
  value       = aws_dynamodb_table.table.arn
}