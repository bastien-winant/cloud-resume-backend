output "arn" {
  description = "ARN of the transform Lambda function."
  value       = aws_lambda_function.transform.arn
}

output "invoke_arn" {
  description = "Invoke ARN of the transform Lambda function."
  value       = aws_lambda_function.transform.invoke_arn
}

output "name" {
  description = "Name of the transform Lambda function."
  value       = aws_lambda_function.transform.function_name
}