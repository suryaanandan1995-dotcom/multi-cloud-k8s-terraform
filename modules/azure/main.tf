# --------------------------------------------------------------------------
# Azure AKS cluster (minimal, self-contained example)
#
# Creates a resource group and an AKS cluster with a system node pool that
# autoscales. Uses a system-assigned managed identity and the Azure CNI
# network plugin. For richer setups see Azure/aks/azurerm in the registry.
# --------------------------------------------------------------------------

resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  # DNS prefix is required and must be unique within the subscription.
  dns_prefix         = var.cluster_name
  kubernetes_version = var.kubernetes_version

  default_node_pool {
    name                 = "system"
    vm_size              = var.node_vm_size
    node_count           = var.node_count
    auto_scaling_enabled = true
    min_count            = var.node_min_count
    max_count            = var.node_max_count
  }

  # Let Azure manage the cluster identity rather than supplying a service principal.
  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin = "azure"
  }

  tags = var.tags
}
