output "arn" {
  description = "ARN of the upload Lambda function"
  value       = aws_lambda_function.upload.arn
}

output "invoke_arn" {
  description = "Invoke ARN of the upload Lambda function"
  value       = aws_lambda_function.upload.invoke_arn
}