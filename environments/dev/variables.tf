# Input variables for the dev environment.

# ----------------------------- Feature flags -------------------------------
# Toggle each cloud independently. Provision one, two, or all three.

variable "enable_aws" {
  description = "Whether to create the AWS EKS cluster."
  type        = bool
  default     = true
}

variable "enable_gcp" {
  description = "Whether to create the GCP GKE cluster."
  type        = bool
  default     = false
}

variable "enable_azure" {
  description = "Whether to create the Azure AKS cluster."
  type        = bool
  default     = false
}

# ------------------------------- Common ------------------------------------

variable "cluster_name" {
  description = "Base name used for clusters across clouds."
  type        = string
  default     = "dev-k8s"
}

variable "kubernetes_version" {
  description = "Kubernetes version requested across all clouds."
  type        = string
  default     = "1.30"
}

# --------------------------------- AWS -------------------------------------

variable "aws_region" {
  description = "AWS region for the EKS cluster."
  type        = string
  default     = "us-east-1"
}

# --------------------------------- GCP -------------------------------------

variable "gcp_project_id" {
  description = "GCP project ID (required when enable_gcp is true)."
  type        = string
  default     = ""
}

variable "gcp_region" {
  description = "GCP region for the GKE cluster."
  type        = string
  default     = "us-central1"
}

# -------------------------------- Azure ------------------------------------

variable "azure_location" {
  description = "Azure region for the AKS cluster."
  type        = string
  default     = "eastus"
}

# --------------------------------- Tags ------------------------------------

variable "tags" {
  description = "Common tags/labels applied to resources."
  type        = map(string)
  default = {
    environment = "dev"
    managed-by  = "terraform"
    project     = "multi-cloud-k8s"
  }
}
