output "arn" {
  description = "ARN of the count Lambda function"
  value       = aws_lambda_function.count.arn
}

output "invoke_arn" {
  description = "Invoke ARN of the count Lambda function"
  value = aws_lambda_function.count.invoke_arn
}