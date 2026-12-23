output "db_endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.main.endpoint
}

output "db_port" {
  description = "RDS port"
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "Database name"
  value       = aws_db_instance.main.db_name
}

output "db_resource_id" {
  description = "RDS resource ID for IAM database authentication"
  value       = aws_db_instance.main.resource_id
}

output "db_instance_id" {
  description = "RDS instance identifier"
  value       = aws_db_instance.main.id
}
output "db_address" {
  description = "RDS hostname without the port"
  value       = aws_db_instance.main.address
}

output "master_secret_arn" {
  description = "ARN of the RDS-managed master user secret"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
