# The identity that GitHub Actions uses to log in to Azure.
# There is no password: Azure trusts short-lived tokens from this repository only.
resource "azurerm_user_assigned_identity" "github" {
  name                = "${var.student_name}-github"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  tags                = local.common_tags
}

# Trust jobs that run on the main branch (push to ACR)
resource "azurerm_federated_identity_credential" "main_branch" {
  name                = "github-main-branch"
  resource_group_name = azurerm_resource_group.rg.name
  parent_id           = azurerm_user_assigned_identity.github.id
  issuer              = "https://token.actions.githubusercontent.com"
  audience            = ["api://AzureADTokenExchange"]
  subject             = "${var.github_subject_prefix}:ref:refs/heads/main"
}

# Trust jobs in the production environment (deploy to AKS, after the approval)
resource "azurerm_federated_identity_credential" "production" {
  name                = "github-production"
  resource_group_name = azurerm_resource_group.rg.name
  parent_id           = azurerm_user_assigned_identity.github.id
  issuer              = "https://token.actions.githubusercontent.com"
  audience            = ["api://AzureADTokenExchange"]
  subject             = "${var.github_subject_prefix}:environment:production"

  # Azure accepts only one change at a time on the same identity
  depends_on = [azurerm_federated_identity_credential.main_branch]
}

# GitHub can push images to the registry
resource "azurerm_role_assignment" "github_acr_push" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_user_assigned_identity.github.principal_id
}

# GitHub can connect to the cluster
resource "azurerm_role_assignment" "github_aks_user" {
  scope                = azurerm_kubernetes_cluster.aks.id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = azurerm_user_assigned_identity.github.principal_id
}
