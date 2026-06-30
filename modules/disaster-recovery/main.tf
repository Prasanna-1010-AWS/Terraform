data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "replica" {
  count = var.enable_replica_bucket ? 1 : 0

  bucket = "${var.name}-${var.environment}-${data.aws_caller_identity.current.account_id}-dr-replica"
  tags   = var.tags
}

resource "aws_s3_bucket_public_access_block" "replica" {
  count = var.enable_replica_bucket ? 1 : 0

  bucket                  = aws_s3_bucket.replica[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "replica" {
  count = var.enable_replica_bucket ? 1 : 0

  bucket = aws_s3_bucket.replica[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "replica" {
  count = var.enable_replica_bucket ? 1 : 0

  bucket = aws_s3_bucket.replica[0].id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = var.kms_key_arn
      sse_algorithm     = "aws:kms"
    }
  }
}
