
variable "project_name" {
  description = "Project name"
  type        = string
}

variable "deployment_bucket_arn" {
  description = "Deployment S3 bucket ARN"
  type        = string
}

variable "db_resource_id" {
  description = "RDS DB resource ID for IAM database authentication"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "db_username" {
  description = "MySQL user the application logs in as"
  type        = string
}
