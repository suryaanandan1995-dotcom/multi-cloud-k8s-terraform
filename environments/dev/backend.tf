# Remote state backend configuration.
#
# Local state is used by default so the repo works out of the box. For team
# use, uncomment ONE of the backends below and run `terraform init -migrate-state`.
# Keep state in a backend that matches your primary cloud.

# ----------------------------- AWS S3 + DynamoDB ---------------------------
# terraform {
#   backend "s3" {
#     bucket         = "my-tf-state-bucket"
#     key            = "multi-cloud-k8s/dev/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "my-tf-state-locks"
#     encrypt        = true
#   }
# }

# ----------------------------- GCS (GCP) -----------------------------------
# terraform {
#   backend "gcs" {
#     bucket = "my-tf-state-bucket"
#     prefix = "multi-cloud-k8s/dev"
#   }
# }

# ----------------------- Azure Blob Storage --------------------------------
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "tfstate-rg"
#     storage_account_name = "mytfstateacct"
#     container_name       = "tfstate"
#     key                  = "multi-cloud-k8s/dev.terraform.tfstate"
#   }
# }
