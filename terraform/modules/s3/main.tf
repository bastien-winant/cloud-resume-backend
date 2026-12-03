resource "aws_s3_bucket" "request_events" {
  bucket           = "${var.name_prefix}-${var.bucket_name}-${var.account_id}-${var.aws_region}-an"
  bucket_namespace = "account-regional"
  force_destroy    = var.environment != "prod"
}

resource "aws_s3_bucket_public_access_block" "request_events" {
  depends_on = [aws_s3_bucket.request_events]

  bucket                  = aws_s3_bucket.request_events.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}