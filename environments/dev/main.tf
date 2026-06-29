# --------------------------------------------------------------------------
# Dev environment: wires the three cloud modules behind feature flags.
#
# Each module is conditionally instantiated using `count` driven by an
# enable_* flag, so you can `make apply` against one, two, or all clouds.
# --------------------------------------------------------------------------

module "aws_eks" {
  source = "../../modules/aws"
  count  = var.enable_aws ? 1 : 0

  cluster_name       = "${var.cluster_name}-aws"
  kubernetes_version = var.kubernetes_version
  region             = var.aws_region
  tags               = var.tags
}

module "gcp_gke" {
  source = "../../modules/gcp"
  count  = var.enable_gcp ? 1 : 0

  project_id         = var.gcp_project_id
  cluster_name       = "${var.cluster_name}-gcp"
  region             = var.gcp_region
  kubernetes_version = var.kubernetes_version
  labels             = var.tags
}

module "azure_aks" {
  source = "../../modules/azure"
  count  = var.enable_azure ? 1 : 0

  cluster_name        = "${var.cluster_name}-azure"
  location            = var.azure_location
  resource_group_name = "${var.cluster_name}-azure-rg"
  kubernetes_version  = var.kubernetes_version
  tags                = var.tags
}
