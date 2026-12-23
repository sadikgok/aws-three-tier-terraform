data "aws_caller_identity" "current" {}

locals {
  files = merge(
    { for f in fileset(var.application_dir, "**") : f => "${var.application_dir}/${f}" if !strcontains(f, "__pycache__") },
    { "global-bundle.pem" = var.ca_bundle_path }
  )

  # Changes whenever any application file changes. It names the S3 folder, so a
  # new release never overwrites the one that running servers were built from.
  release_id = substr(sha256(join("", [for f in sort(keys(local.files)) : "${f}${filesha256(local.files[f])}"])), 0, 12)
}

resource "aws_s3_bucket" "artifacts" {
  bucket = "${var.project_name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}-artifacts"

  # Everything in here is uploaded by Terraform, so it is safe to delete.
  force_destroy = true

  tags = {
    Name    = "${var.project_name}-artifacts"
    Purpose = "Application deployment"
  }
}

resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "release" {
  for_each = local.files

  bucket      = aws_s3_bucket.artifacts.id
  key         = "releases/${local.release_id}/${each.key}"
  source      = each.value
  source_hash = filesha256(each.value)
}
