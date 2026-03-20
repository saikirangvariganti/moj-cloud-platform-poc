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

# ── RDS PostgreSQL Instance ───────────────────────────────────
resource "aws_db_instance" "main" {
  identifier              = var.db_identifier
  engine                  = "postgres"
  engine_version          = "15.4"
  instance_class          = var.db_instance_class
  allocated_storage       = 20
  max_allocated_storage   = 100
  storage_type            = "gp3"
  storage_encrypted       = true
  kms_key_id              = aws_kms_key.rds.arn

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  multi_az               = var.environment == "prod" ? true : false
  publicly_accessible    = false
  deletion_protection    = var.environment == "prod" ? true : false
  skip_final_snapshot    = var.environment != "prod"
  final_snapshot_identifier = "${var.db_identifier}-final-snapshot"

  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]

  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name

  tags = {
    Name        = var.db_identifier
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = "moj-justice-redact"
  }
}

# ── KMS Key for RDS ───────────────────────────────────────────
resource "aws_kms_key" "rds" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name      = "${var.db_identifier}-rds-kms"
    ManagedBy = "Terraform"
  }
}

# ── DB Subnet Group ───────────────────────────────────────────
resource "aws_db_subnet_group" "main" {
  name       = "${var.db_identifier}-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name      = "${var.db_identifier}-subnet-group"
    ManagedBy = "Terraform"
  }
}

# ── Security Group: RDS ───────────────────────────────────────
resource "aws_security_group" "rds" {
  name        = "${var.db_identifier}-rds-sg"
  description = "Security group for RDS PostgreSQL — allow only from EKS nodes"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.allowed_security_groups
    description     = "PostgreSQL from EKS nodes"
  }

  tags = {
    Name      = "${var.db_identifier}-rds-sg"
    ManagedBy = "Terraform"
  }
}
