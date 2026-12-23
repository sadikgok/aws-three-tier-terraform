# RDS subnet group across two Availability Zones
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = var.subnet_ids

  description = "Private database subnets across two AZs"

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

# MySQL RDS instance
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-mysql"

  engine         = "mysql"
  engine_version = var.engine_version

  # Refuse paid Extended Support instead of being enrolled automatically.
  engine_lifecycle_support = "open-source-rds-extended-support-disabled"

  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "appdb"
  username = "dbadmin"

  manage_master_user_password = true

  iam_database_authentication_enabled = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.security_group_id]

  publicly_accessible = false
  multi_az            = var.multi_az

  storage_encrypted = true

  backup_retention_period = 1

  enabled_cloudwatch_logs_exports = [
    "error",
    "slowquery"
  ]

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name = "${var.project_name}-mysql"
    Tier = "database"
  }
}
