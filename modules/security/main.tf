
# Security Group resources

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for public ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-ec2-sg"
  description = "Security group for private application EC2"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Security group for private RDS"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

# ALB inbound: HTTP from internet

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  description = "HTTP from internet"
  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
  cidr_ipv4   = "0.0.0.0/0"
}

# ALB outbound: application traffic to EC2

resource "aws_vpc_security_group_egress_rule" "alb_to_ec2" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.ec2.id

  description = "Forward traffic to application EC2"
  ip_protocol = "tcp"
  from_port   = 8000
  to_port     = 8000
}

# EC2 inbound: only from ALB

resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb" {
  security_group_id            = aws_security_group.ec2.id
  referenced_security_group_id = aws_security_group.alb.id

  description = "Application traffic only from ALB"
  ip_protocol = "tcp"
  from_port   = 8000
  to_port     = 8000
}

# EC2 outbound: HTTPS

resource "aws_vpc_security_group_egress_rule" "ec2_https" {
  security_group_id = aws_security_group.ec2.id

  description = "HTTPS outbound"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
  cidr_ipv4   = "0.0.0.0/0"
}

# RDS inbound: only from EC2

resource "aws_vpc_security_group_ingress_rule" "rds_from_ec2" {
  security_group_id            = aws_security_group.rds.id
  referenced_security_group_id = aws_security_group.ec2.id

  description = "MySQL only from application EC2"
  ip_protocol = "tcp"
  from_port   = 3306
  to_port     = 3306
}

# Security Group for VPC Interface Endpoints
resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project_name}-vpc-endpoints-sg"
  description = "Allow HTTPS from private application EC2 to VPC endpoints"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-vpc-endpoints-sg"
  }
}

# Allow HTTPS from application EC2 to interface endpoints
resource "aws_vpc_security_group_ingress_rule" "endpoints_from_ec2" {
  security_group_id            = aws_security_group.vpc_endpoints.id
  referenced_security_group_id = aws_security_group.ec2.id

  description = "HTTPS from application EC2"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

resource "aws_vpc_security_group_egress_rule" "ec2_to_rds" {
  security_group_id            = aws_security_group.ec2.id
  referenced_security_group_id = aws_security_group.rds.id

  description = "Allow MySQL traffic from EC2 to RDS"
  ip_protocol = "tcp"
  from_port   = 3306
  to_port     = 3306
}

