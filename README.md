# moj-cloud-platform-poc

AWS cloud platform POC for a secure government workload, modelled on the Ministry of Justice Justice Redact platform. Demonstrates:
- Terraform-provisioned EKS cluster with minimal-OS Docker containers
- RDS PostgreSQL database with automated backups
- S3 object storage with versioning and lifecycle policies
- SQS message queuing for async PII redaction job processing
- GitHub Actions CI/CD with IaC security scanning
- Prometheus + Grafana observability with CloudWatch integration
- IRSA least-privilege IAM and OPA Gatekeeper admission control
- Agile-ready: structured for sprint-based MVP delivery

## Stack

| Layer | Technology |
|---|---|
| Cloud | AWS (EKS, RDS, S3, SQS, EC2, IAM, CloudWatch) |
| IaC | Terraform |
| Containers | Docker (minimal-OS), Kubernetes (EKS), Helm |
| CI/CD | GitHub Actions |
| Observability | Prometheus, Grafana, CloudWatch, ELK Stack |
| Security | IRSA, OPA Gatekeeper, Security Hub |
| Scripting | Python, Bash |
| Methodology | Agile / Scrum |

## Repository Structure

```
.
├── terraform/
│   ├── eks/           # EKS cluster, node groups, IRSA
│   ├── rds/           # PostgreSQL RDS module
│   ├── s3/            # Object storage with lifecycle
│   └── sqs/           # Message queuing for job processing
├── docker/
│   └── app/           # Minimal-OS Dockerfile (non-root)
├── k8s/
│   ├── gatekeeper/    # OPA admission control policies
│   ├── monitoring/    # Prometheus + Grafana manifests
│   └── apps/          # Application Helm charts
├── ci/
│   └── security-scan/ # IaC security scanning (tfsec, checkov)
├── tests/
│   └── test_*.py      # Infrastructure and security tests
├── .github/
│   └── workflows/
│       └── ci.yml     # GitHub Actions CI pipeline
├── Makefile
├── requirements.txt
└── .gitignore
```

## Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Run all tests
make test

# Provision infrastructure
cd terraform/eks && terraform init && terraform plan

# Deploy application
helm upgrade --install app k8s/apps/ --namespace justice-redact
```

## Tests

```bash
pytest tests/ -v
```

Expected: 12 tests, all passing.
