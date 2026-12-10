output "resource_group_name" {
  description = "Existing Resource Group name"
  value       = data.azurerm_resource_group.main.name
}

output "aks_cluster_name" {
  description = "AKS cluster name"
  value       = azurerm_kubernetes_cluster.main.name
}

output "aks_id" {
  description = "AKS resource ID"
  value       = azurerm_kubernetes_cluster.main.id
}

output "aks_oidc_issuer_url" {
  description = "AKS OIDC issuer URL"
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
}

output "aks_fqdn" {
  description = "AKS FQDN"
  value       = azurerm_kubernetes_cluster.main.fqdn
}

output "keyvault_name" {
  description = "Key Vault name"
  value       = azurerm_key_vault.docker.name
}

output "keyvault_uri" {
  description = "Key Vault URI"
  value       = azurerm_key_vault.docker.vault_uri
}

output "managed_identity_name" {
  description = "Managed Identity name"
  value       = azurerm_user_assigned_identity.keyvault_reader.name
}

output "managed_identity_client_id" {
  description = "Managed Identity client ID"
  value       = azurerm_user_assigned_identity.keyvault_reader.client_id
}

output "managed_identity_principal_id" {
  description = "Managed Identity principal ID"
  value       = azurerm_user_assigned_identity.keyvault_reader.principal_id
}

output "tenant_id" {
  description = "Azure tenant ID"
  value       = data.azurerm_client_config.current.tenant_id
}

output "federated_identity_subject" {
  description = "Federated identity Kubernetes service account subject"
  value       = azurerm_federated_identity_credential.aks.subject
}
