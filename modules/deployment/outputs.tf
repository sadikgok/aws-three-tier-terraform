
output "bucket_name" {
  value = aws_s3_bucket.artifacts.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.artifacts.arn
}

output "release_s3_uri" {
  description = "S3 folder of the current application release"
  value       = "s3://${aws_s3_bucket.artifacts.bucket}/releases/${local.release_id}"

  # Consumers must not start before every file is uploaded.
  depends_on = [aws_s3_object.release]
}
