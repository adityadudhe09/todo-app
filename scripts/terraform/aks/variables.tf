
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group for AKS, Key Vault and Managed Identity"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus"
}

# AKS configuration

variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = "KodeKloud"
}

variable "dns_prefix" {
  description = "AKS DNS prefix"
  type        = string
  default     = "KodeKloud-dns"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.35.0"
}

variable "nodepool_name" {
  description = "System node pool name"
  type        = string
  default     = "agentpool"
}

variable "node_vm_size" {
  description = "Node VM size"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "node_count" {
  description = "Initial node count"
  type        = number
  default     = 1
}

variable "min_nodes" {
  description = "Minimum node count"
  type        = number
  default     = 1
}

variable "max_nodes" {
  description = "Maximum node count"
  type        = number
  default     = 2
}

variable "os_disk_size_gb" {
  description = "Node OS disk size"
  type        = number
  default     = 128
}

variable "max_pods" {
  description = "Maximum pods per node"
  type        = number
  default     = 110
}

variable "availability_zones" {
  description = "Availability zones for the system node pool"
  type        = list(string)
  default     = ["1", "2", "3"]
}

# AKS networking

variable "network_plugin" {
  description = "AKS network plugin"
  type        = string
  default     = "azure"
}

variable "network_plugin_mode" {
  description = "AKS network plugin mode"
  type        = string
  default     = "overlay"
}

variable "network_data_plane" {
  description = "AKS network data plane"
  type        = string
  default     = "azure"
}

variable "pod_cidr" {
  description = "Pod address range"
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "Kubernetes service address range"
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "Kubernetes DNS service IP"
  type        = string
  default     = "10.0.0.10"
}

variable "outbound_type" {
  description = "AKS outbound traffic type"
  type        = string
  default     = "loadBalancer"
}

variable "outbound_ip_count" {
  description = "Managed outbound IP count"
  type        = number
  default     = 1
}

# Key Vault

variable "keyvault_name" {
  description = "Azure Key Vault name"
  type        = string
  default     = "docker-akv"
}

variable "keyvault_soft_delete_days" {
  description = "Key Vault soft delete retention days"
  type        = number
  default     = 7
}

# Managed Identity and Workload Identity

variable "identity_name" {
  description = "User assigned managed identity name"
  type        = string
  default     = "uami-aks-kv-reader"
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace for ESO"
  type        = string
  default     = "external-secrets"
}

variable "kubernetes_service_account" {
  description = "Kubernetes service account used for Azure Workload Identity"
  type        = string
  default     = "external-secrets-sa"
}
