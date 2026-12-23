variable "project_name" {
  description = "Project name"
  type        = string
}

variable "subnet_ids" {
  description = "Private database subnet IDs"
  type        = list(string)
}

variable "security_group_id" {
  description = "RDS security group ID"
  type        = string
}

variable "engine_version" {
  description = "MySQL engine version"
  type        = string
}