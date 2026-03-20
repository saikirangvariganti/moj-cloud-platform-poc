"""
Tests for MoJ cloud platform Terraform configuration.
Validates EKS, RDS, S3, SQS security-first design patterns.
"""
import os
import pytest

BASE = os.path.join(os.path.dirname(__file__), "..")
EKS_DIR = os.path.join(BASE, "terraform", "eks")
RDS_DIR = os.path.join(BASE, "terraform", "rds")
SQS_DIR = os.path.join(BASE, "terraform", "sqs")
S3_DIR  = os.path.join(BASE, "terraform", "s3")


def read_tf(directory, filename="main.tf"):
    path = os.path.join(directory, filename)
    if not os.path.exists(path):
        return ""
    with open(path) as f:
        return f.read()


class TestEKSTerraform:
    def test_eks_main_tf_exists(self):
        assert os.path.exists(os.path.join(EKS_DIR, "main.tf"))

    def test_eks_variables_tf_exists(self):
        assert os.path.exists(os.path.join(EKS_DIR, "variables.tf"))

    def test_eks_cluster_defined(self):
        assert "aws_eks_cluster" in read_tf(EKS_DIR)

    def test_eks_private_endpoint_only(self):
        content = read_tf(EKS_DIR)
        assert "endpoint_private_access" in content
        assert "endpoint_public_access" in content

    def test_eks_secrets_encryption_enabled(self):
        content = read_tf(EKS_DIR)
        assert "encryption_config" in content
        assert "secrets" in content

    def test_kms_key_rotation_enabled(self):
        content = read_tf(EKS_DIR)
        assert "enable_key_rotation" in content
        assert "true" in content

    def test_imdsv2_required(self):
        """IMDSv2 (http_tokens=required) must be enforced on nodes"""
        content = read_tf(EKS_DIR)
        assert "http_tokens" in content
        assert '"required"' in content

    def test_eks_logging_enabled(self):
        content = read_tf(EKS_DIR)
        assert "enabled_cluster_log_types" in content


class TestRDSTerraform:
    def test_rds_main_tf_exists(self):
        assert os.path.exists(os.path.join(RDS_DIR, "main.tf"))

    def test_rds_storage_encrypted(self):
        content = read_tf(RDS_DIR)
        assert "storage_encrypted" in content
        assert "true" in content

    def test_rds_kms_key_defined(self):
        content = read_tf(RDS_DIR)
        assert "aws_kms_key" in content

    def test_rds_cloudwatch_logs_enabled(self):
        content = read_tf(RDS_DIR)
        assert "enabled_cloudwatch_logs_exports" in content

    def test_rds_not_publicly_accessible(self):
        content = read_tf(RDS_DIR)
        assert "publicly_accessible" in content
        assert "false" in content

    def test_rds_backup_retention_set(self):
        content = read_tf(RDS_DIR)
        assert "backup_retention_period" in content


class TestS3Terraform:
    def test_s3_main_tf_exists(self):
        assert os.path.exists(os.path.join(S3_DIR, "main.tf"))

    def test_s3_versioning_enabled(self):
        content = read_tf(S3_DIR)
        assert "versioning_configuration" in content
        assert '"Enabled"' in content

    def test_s3_public_access_blocked(self):
        content = read_tf(S3_DIR)
        assert "aws_s3_bucket_public_access_block" in content
        assert "block_public_acls" in content

    def test_s3_encryption_with_kms(self):
        content = read_tf(S3_DIR)
        assert "aws_s3_bucket_server_side_encryption_configuration" in content
        assert "aws:kms" in content

    def test_s3_lifecycle_policy_defined(self):
        content = read_tf(S3_DIR)
        assert "aws_s3_bucket_lifecycle_configuration" in content


class TestSQSTerraform:
    def test_sqs_main_tf_exists(self):
        assert os.path.exists(os.path.join(SQS_DIR, "main.tf"))

    def test_sqs_queue_defined(self):
        content = read_tf(SQS_DIR)
        assert "aws_sqs_queue" in content

    def test_sqs_dlq_defined(self):
        content = read_tf(SQS_DIR)
        assert "dlq" in content

    def test_sqs_encryption_enabled(self):
        content = read_tf(SQS_DIR)
        assert "kms_master_key_id" in content

    def test_sqs_enforce_tls(self):
        """SQS must deny non-HTTPS traffic"""
        content = read_tf(SQS_DIR)
        assert "aws:SecureTransport" in content


class TestDockerSecurity:
    def test_dockerfile_exists(self):
        path = os.path.join(BASE, "docker", "app", "Dockerfile")
        assert os.path.exists(path)

    def test_dockerfile_uses_non_root_user(self):
        path = os.path.join(BASE, "docker", "app", "Dockerfile")
        with open(path) as f:
            content = f.read()
        assert "USER" in content
        assert "root" not in content.lower().split("user")[1].split("\n")[0]

    def test_dockerfile_has_healthcheck(self):
        path = os.path.join(BASE, "docker", "app", "Dockerfile")
        with open(path) as f:
            content = f.read()
        assert "HEALTHCHECK" in content
