output "ec2_role_arn" {
  description = "IAM Role ARN for EC2"
  value       = aws_iam_role.ec2.arn
}

output "ec2_instance_profile_name" {
  description = "Instance Profile name for EC2"
  value       = aws_iam_instance_profile.ec2.name
}