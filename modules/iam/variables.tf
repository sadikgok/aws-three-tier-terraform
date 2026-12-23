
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

variable "master_secret_arn" {
  description = "RDS master secret ARN"
  type        = string
}