resource "aws_s3_bucket" "logs" {
  bucket           = "${var.name_prefix}-${var.bucket_name}-${var.account_id}-${var.aws_region}-an"
  bucket_namespace = "account-regional"
  force_destroy    = var.environment != "prod"
}

resource "aws_s3_bucket_public_access_block" "logs" {
  depends_on = [aws_s3_bucket.logs]

  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}