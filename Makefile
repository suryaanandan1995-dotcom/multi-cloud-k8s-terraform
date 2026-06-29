# Makefile for multi-cloud-k8s-terraform
#
# Wraps Terraform commands against the dev environment. Override the target
# environment with `make plan ENV=staging` once more environments exist.

ENV ?= dev
TF_DIR := environments/$(ENV)
# Pass extra args through, e.g. `make plan ARGS="-target=module.aws_eks"`.
ARGS ?=

.DEFAULT_GOAL := help

.PHONY: help init plan apply destroy fmt validate

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

init: ## Initialize Terraform in the target environment
	terraform -chdir=$(TF_DIR) init $(ARGS)

plan: ## Show an execution plan
	terraform -chdir=$(TF_DIR) plan $(ARGS)

apply: ## Provision/update clusters (one command, all enabled clouds)
	terraform -chdir=$(TF_DIR) apply $(ARGS)

destroy: ## Tear down all provisioned clusters
	terraform -chdir=$(TF_DIR) destroy $(ARGS)

fmt: ## Format all Terraform files recursively
	terraform fmt -recursive

validate: ## Validate every module and environment (no backend/credentials)
	@set -e; \
	for dir in modules/aws modules/gcp modules/azure $(TF_DIR); do \
		echo "==> validating $$dir"; \
		terraform -chdir=$$dir init -backend=false >/dev/null; \
		terraform -chdir=$$dir validate; \
	done
