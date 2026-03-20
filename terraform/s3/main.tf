terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ── S3: Redacted Documents Store ─────────────────────────────
resource "aws_s3_bucket" "redacted_docs" {
  bucket = var.bucket_name

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = "moj-justice-redact"
    DataClass   = "Official-Sensitive"
  }
}

resource "aws_s3_bucket_versioning" "redacted_docs" {
  bucket = aws_s3_bucket.redacted_docs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "redacted_docs" {
  bucket = aws_s3_bucket.redacted_docs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "redacted_docs" {
  bucket                  = aws_s3_bucket.redacted_docs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "redacted_docs" {
  bucket = aws_s3_bucket.redacted_docs.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER"
    }

    expiration {
      days = 2555  # 7 years — government retention policy
    }
  }
}

# ── KMS Key for S3 ────────────────────────────────────────────
resource "aws_kms_key" "s3" {
  description             = "KMS key for S3 server-side encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name      = "${var.bucket_name}-s3-kms"
    ManagedBy = "Terraform"
  }
}

resource "aws_s3_bucket_logging" "redacted_docs" {
  bucket = aws_s3_bucket.redacted_docs.id

  target_bucket = aws_s3_bucket.redacted_docs.id
  target_prefix = "access-logs/"
}
