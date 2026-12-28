locals {
  common_tags = {
    Project     = "Final"
    StudentName = var.student_name
  }
}

# 1. Resource group: the folder that holds the project resources
resource "azurerm_resource_group" "rg" {
  name     = "${var.student_name}-final-rg"
  location = var.location
  tags     = local.common_tags
}

# 2. Container registry: stores the Docker images
resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false # no username and password
  tags                = local.common_tags
}

# 3. Kubernetes cluster: runs the app
resource "azurerm_kubernetes_cluster" "aks" {
  name                = "${var.student_name}-aks"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  dns_prefix          = "${var.student_name}-aks"
  sku_tier            = "Free" # the control plane is free, we pay for the nodes

  default_node_pool {
    name            = "default"
    node_count      = var.node_count
    vm_size         = var.node_size
    os_disk_size_gb = 32 # the default is 128 GB, which costs more
  }

  # Azure creates and manages an identity for the cluster
  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# 4. AKS + ACR integration: the nodes can pull images without any secret
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}
