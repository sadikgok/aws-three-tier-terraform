variable "project_name" {
  description = "Project name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "subnet_ids" {
  description = "Private application subnet IDs"
  type        = list(string)
}

variable "route_table_id" {
  description = "Private application route table ID"
  type        = string
}

variable "security_group_id" {
  description = "Security Group for interface endpoints"
  type        = string
}