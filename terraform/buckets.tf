# S3 BUCKET FOR STORING API REQUEST EVENTS
resource "aws_s3_bucket" "request_events_bucket" {
  bucket           = format("%s-request-events-%s-%s-an", var.project_name, data.aws_caller_identity.current.account_id, data.aws_region.current.region)
  bucket_namespace = "account-regional"
  force_destroy    = true

  tags = {
    Project     = var.project_name
    Environment = var.project_region
  }
}

resource "aws_s3_bucket_public_access_block" "request_events_bucket_access_block" {
  bucket = aws_s3_bucket.request_events_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}