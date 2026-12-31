output "upload_visit_endpoint" {
  description = "API endpoint for uploading a visit log"
  value       = module.api.upload_endpoint
}

output "get_visit_endpoint" {
  description = "API endpoint for retrieving the visit count"
  value       = module.api.get_endpoint
}