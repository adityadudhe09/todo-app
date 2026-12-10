data "azurerm_client_config" "current" {}

# Existing AKS
data "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  resource_group_name = var.resource_group_name
}

# Existing Key Vault
data "azurerm_key_vault" "docker" {
  name                = var.keyvault_name
  resource_group_name = var.resource_group_name
}

# User Assigned Managed Identity
resource "azurerm_user_assigned_identity" "keyvault_reader" {
  name                = var.identity_name
  resource_group_name = var.resource_group_name
  location            = data.azurerm_kubernetes_cluster.aks.location

  tags = {
    Environment = "Learning"
    ManagedBy   = "Terraform"
    Purpose     = "AKS Key Vault Access"
  }
}

# Key Vault Secrets User role
resource "azurerm_role_assignment" "keyvault_reader" {
  scope                = data.azurerm_key_vault.docker.id
  role_definition_name = "Key Vault Secrets User"

  principal_id   = azurerm_user_assigned_identity.keyvault_reader.principal_id
  principal_type = "ServicePrincipal"
}

# Federated Identity Credential
resource "azurerm_federated_identity_credential" "aks" {
  name = "fic-aks-external-secrets"

  user_assigned_identity_id = azurerm_user_assigned_identity.keyvault_reader.id

  issuer = data.azurerm_kubernetes_cluster.aks.oidc_issuer_url

  subject = "system:serviceaccount:${var.kubernetes_namespace}:${var.kubernetes_service_account}"

  audience = [
    "api://AzureADTokenExchange"
  ]
}
