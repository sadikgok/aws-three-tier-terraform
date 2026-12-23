output "deployment_bucket_name" {
  description = "S3 bucket for application deployment"
  value       = module.deployment.bucket_name
}

output "deployment_bucket_arn" {
  description = "S3 deployment bucket ARN"
  value       = module.deployment.bucket_arn
}
