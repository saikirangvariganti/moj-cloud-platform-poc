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

# ── SQS: PII Redaction Job Queue ─────────────────────────────
resource "aws_sqs_queue" "redaction_jobs" {
  name                       = "${var.queue_name_prefix}-redaction-jobs"
  visibility_timeout_seconds = 300
  message_retention_seconds  = 86400
  receive_wait_time_seconds  = 20

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.redaction_dlq.arn
    maxReceiveCount     = 3
  })

  kms_master_key_id                 = "alias/aws/sqs"
  kms_data_key_reuse_period_seconds = 300

  tags = {
    Name        = "${var.queue_name_prefix}-redaction-jobs"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = "moj-justice-redact"
  }
}

# ── SQS: Dead Letter Queue ────────────────────────────────────
resource "aws_sqs_queue" "redaction_dlq" {
  name                      = "${var.queue_name_prefix}-redaction-dlq"
  message_retention_seconds = 1209600  # 14 days

  kms_master_key_id                 = "alias/aws/sqs"
  kms_data_key_reuse_period_seconds = 300

  tags = {
    Name        = "${var.queue_name_prefix}-redaction-dlq"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = "moj-justice-redact"
  }
}

# ── SQS Queue Policy ─────────────────────────────────────────
resource "aws_sqs_queue_policy" "redaction_jobs" {
  queue_url = aws_sqs_queue.redaction_jobs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Deny"
        Principal = "*"
        Action = "sqs:*"
        Resource = aws_sqs_queue.redaction_jobs.arn
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}
