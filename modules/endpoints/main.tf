# Session Manager needs only these two. Add "logs" when the CloudWatch agent is
# installed. Secrets Manager is not needed: the app never reads a secret.
locals {
  interface_services = toset(["ssm", "ssmmessages"])
}

# Interface VPC Endpoints
resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_services

  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = var.subnet_ids
  security_group_ids = [var.security_group_id]

  tags = {
    Name    = "${var.project_name}-${each.key}-endpoint"
    Project = var.project_name
  }
}

# S3 Gateway VPC Endpoint
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    var.route_table_id
  ]

  tags = {
    Name    = "${var.project_name}-s3-endpoint"
    Project = var.project_name
  }
}
