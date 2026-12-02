resource "aws_s3_bucket" "logs" {
  bucket           = format("%s-request-events-%s-%s-an", var.bucket_prefix, var.account_id, var.aws_region)
  bucket_namespace = "account-regional"
  force_destroy    = var.environment != "prod"
  tags             = var.tags
}

resource "aws_s3_bucket_public_access_block" "logs" {
  depends_on = [aws_s3_bucket.logs]

  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}