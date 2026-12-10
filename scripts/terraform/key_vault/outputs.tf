output "managed_identity_name" {
  value = azurerm_user_assigned_identity.keyvault_reader.name
}

output "managed_identity_client_id" {
  value = azurerm_user_assigned_identity.keyvault_reader.client_id
}

output "managed_identity_principal_id" {
  value = azurerm_user_assigned_identity.keyvault_reader.principal_id
}

output "tenant_id" {
  value = data.azurerm_client_config.current.tenant_id
}

output "keyvault_uri" {
  value = data.azurerm_key_vault.docker.vault_uri
}

output "aks_oidc_issuer_url" {
  value = data.azurerm_kubernetes_cluster.aks.oidc_issuer_url
}

output "federated_subject" {
  value = azurerm_federated_identity_credential.aks.subject
}
