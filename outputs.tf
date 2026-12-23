output "deployment_bucket_name" {
  description = "S3 bucket for application deployment"
  value       = module.deployment.bucket_name
}

output "deployment_bucket_arn" {
  description = "S3 deployment bucket ARN"
  value       = module.deployment.bucket_arn
}

output "alb_url" {
  description = "Public URL of the application"
  value       = "http://${module.load_balancer.alb_dns_name}"
}

output "instance_id" {
  description = "Application server ID"
  value       = module.compute.instance_id
}

output "aws_region" {
  description = "AWS region"
  value       = var.aws_region
}

output "db_app_username" {
  description = "MySQL application user"
  value       = var.db_app_username
}

output "db_name" {
  description = "Database name"
  value       = module.database.db_name
}

output "db_master_secret_arn" {
  description = "RDS master secret, used only by scripts/create_db_user.py"
  value       = module.database.master_secret_arn
}

output "db_tunnel_command" {
  description = "Opens localhost:3307 -> RDS through Session Manager"
  value       = "aws ssm start-session --region ${var.aws_region} --target ${module.compute.instance_id} --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters \"host=${module.database.db_address},portNumber=3306,localPortNumber=3307\""
}
