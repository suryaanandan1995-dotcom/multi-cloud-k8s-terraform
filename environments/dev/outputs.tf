# Aggregated outputs for the dev environment.
# Each value is null when its cloud is disabled (count = 0).

output "aws_kubeconfig_command" {
  description = "Command to fetch the AWS EKS kubeconfig (null if disabled)."
  value       = var.enable_aws ? module.aws_eks[0].kubeconfig_command : null
}

output "gcp_kubeconfig_command" {
  description = "Command to fetch the GCP GKE kubeconfig (null if disabled)."
  value       = var.enable_gcp ? module.gcp_gke[0].kubeconfig_command : null
}

output "azure_kubeconfig_command" {
  description = "Command to fetch the Azure AKS kubeconfig (null if disabled)."
  value       = var.enable_azure ? module.azure_aks[0].kubeconfig_command : null
}
