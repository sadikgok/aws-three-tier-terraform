# Application server. It installs itself from S3 on first boot (user_data).
resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
  iam_instance_profile   = var.instance_profile_name

  associate_public_ip_address = false

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    release_s3_uri = var.release_s3_uri
    aws_region     = var.aws_region
    db_host        = var.db_host
    db_name        = var.db_name
    db_username    = var.db_username
  })

  # A new release or setting builds a new server instead of patching this one.
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name = "${var.project_name}-app-server"
    Tier = "application"
  }

  lifecycle {
    # A newly published AMI must not replace the server during an unrelated apply.
    ignore_changes = [ami]
  }
}
