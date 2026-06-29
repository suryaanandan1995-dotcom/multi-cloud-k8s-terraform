# Outputs exposed by the Azure AKS module.

output "cluster_name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.name
}

output "resource_group_name" {
  description = "Resource group containing the cluster."
  value       = azurerm_resource_group.this.name
}

output "cluster_endpoint" {
  description = "API server FQDN for the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.fqdn
}

output "kube_config" {
  description = "Raw kubeconfig for the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.kube_config_raw
  sensitive   = true
}

output "kubeconfig_command" {
  description = "Command to update the local kubeconfig for this cluster."
  value       = "az aks get-credentials --resource-group ${azurerm_resource_group.this.name} --name ${azurerm_kubernetes_cluster.this.name}"
}
