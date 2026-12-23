variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "three-tier-rebuild"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.30.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
  default     = ["eu-north-1a", "eu-north-1b"]
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "db_engine_version" {
  description = "MySQL version. Major.minor only, so RDS picks the patch release"
  type        = string
  default     = "8.4"
}

variable "db_multi_az" {
  description = "Run RDS with a standby in a second AZ (roughly doubles the RDS cost)"
  type        = bool
  default     = false
}

variable "db_app_username" {
  description = "MySQL user the application logs in as with an IAM token"
  type        = string
  default     = "appuser"
}
