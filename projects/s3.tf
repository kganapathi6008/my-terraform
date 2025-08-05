locals {
  s3_buckets = flatten([for p in var.projects: p.s3])
}

resource "aws_s3_bucket" "s3_buckets" {
  for_each = toset(local.s3_buckets)

  bucket = each.value

  tags = {
    Name          = each.value
    Environment   = var.environment
    BackupEnabled = var.s3_backup_enabled
  }
}

resource "aws_s3_bucket_versioning" "s3_buckets" {
  for_each = aws_s3_bucket.s3_buckets

  bucket = each.value.bucket
  versioning_configuration {
    status = var.s3_versioning_enabled ? "Enabled" : "Disabled"
  }
}
