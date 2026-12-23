output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "ec2_security_group_id" {
  value = aws_security_group.ec2.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}

output "vpc_endpoints_security_group_id" {
  description = "Security Group ID for VPC Interface Endpoints"
  value       = aws_security_group.vpc_endpoints.id
}