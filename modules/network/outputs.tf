
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value = [
    for key, subnet in aws_subnet.this :
    subnet.id if local.subnets[key].tier == "public"
  ]
}

output "app_subnet_ids" {
  description = "Application private subnet IDs"
  value = [
    for key, subnet in aws_subnet.this :
    subnet.id if local.subnets[key].tier == "app"
  ]
}

output "database_subnet_ids" {
  description = "Database private subnet IDs"
  value = [
    for key, subnet in aws_subnet.this :
    subnet.id if local.subnets[key].tier == "database"
  ]
}

output "app_route_table_id" {
  description = "Private application route table ID"
  value       = aws_route_table.app.id
}