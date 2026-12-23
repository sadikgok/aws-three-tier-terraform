
variable "project_name" {
  description = "Project name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "application_dir" {
  description = "Local directory with app.py, requirements.txt and packages/"
  type        = string
}

variable "ca_bundle_path" {
  description = "Local path of the RDS CA bundle"
  type        = string
}
