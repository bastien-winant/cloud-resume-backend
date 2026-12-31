output "arn" {
  description = "ARN of the get Lambda function."
  value       = aws_lambda_function.get.arn
}

output "invoke_arn" {
  description = "Invoke ARN of the get Lambda function."
  value       = aws_lambda_function.get.invoke_arn
}

output "name" {
  description = "Name of the get Lambda function."
  value       = aws_lambda_function.get.function_name
}
