output "interface_endpoint_ids" {
  description = "Interface VPC Endpoint IDs"
  value = {
    for key, endpoint in aws_vpc_endpoint.interface :
    key => endpoint.id
  }
}

output "s3_endpoint_id" {
  description = "S3 Gateway Endpoint ID"
  value       = aws_vpc_endpoint.s3.id
}