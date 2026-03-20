.PHONY: test lint terraform-plan security-scan

test:
	pytest tests/ -v

lint:
	python -m py_compile tests/*.py
	echo "Lint passed"

terraform-plan:
	cd terraform/eks && terraform init -backend=false && terraform validate

security-scan:
	checkov -d terraform/ --quiet
	tfsec terraform/

all: lint test
