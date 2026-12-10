variable "resource_group_name" {
  description = "Existing Resource Group containing AKS, Key Vault and Managed Identity"
  type        = string
}

variable "aks_name" {
  description = "Existing AKS cluster name"
  type        = string
}

variable "keyvault_name" {
  description = "Azure Key Vault name"
  type        = string
}

variable "identity_name" {
  description = "User Assigned Managed Identity name"
  type        = string
  default     = "uami-aks-kv-reader"
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace for ESO identity"
  type        = string
  default     = "external-secrets"
}

variable "kubernetes_service_account" {
  description = "Kubernetes service account for ESO"
  type        = string
  default     = "external-secrets-sa"
}
