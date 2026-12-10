
# Get current Azure subscription and tenant information

data "azurerm_client_config" "current" {}

# --------------------------------------------------
# Resource Group
# --------------------------------------------------

data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# --------------------------------------------------
# AKS Cluster
# --------------------------------------------------

resource "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name

  dns_prefix         = var.dns_prefix
  kubernetes_version = var.kubernetes_version

  sku_tier     = "Free"
  support_plan = "KubernetesOfficial"

  # No automatic Kubernetes version upgrade channel.
  # Omitting automatic_upgrade_channel gives "none".
  node_os_upgrade_channel = "NodeImage"

  role_based_access_control_enabled = true
  oidc_issuer_enabled               = true
  workload_identity_enabled         = true

  identity {
    type = "SystemAssigned"
  }

  # Required by the current AzureRM provider.
  # Keep traditional manually managed node pools.
  node_provisioning_profile {
    mode               = "Manual"
    default_node_pools = "None"
  }

  default_node_pool {
    name       = var.nodepool_name
    vm_size    = var.node_vm_size
    node_count = var.node_count

    type            = "VirtualMachineScaleSets"
    os_disk_size_gb = var.os_disk_size_gb
    os_disk_type    = "Managed"
    os_sku          = "Ubuntu"
    max_pods        = var.max_pods

    zones = var.availability_zones

    auto_scaling_enabled = true
    min_count            = var.min_nodes
    max_count            = var.max_nodes
  }

  network_profile {
    network_plugin      = var.network_plugin
    network_plugin_mode = var.network_plugin_mode
    network_data_plane  = var.network_data_plane

    pod_cidr       = var.pod_cidr
    service_cidr   = var.service_cidr
    dns_service_ip = var.dns_service_ip

    load_balancer_sku = "standard"
    outbound_type     = var.outbound_type

    load_balancer_profile {
      managed_outbound_ip_count = var.outbound_ip_count
      backend_pool_type         = "NodeIPConfiguration"
    }
  }

  tags = {
    Environment = "Learning"
    ManagedBy   = "Terraform"
    Purpose     = "Kubernetes Workload Identity"
  }
}

# --------------------------------------------------
# Azure Key Vault
# --------------------------------------------------

resource "azurerm_key_vault" "docker" {
  name                = var.keyvault_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name

  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = var.keyvault_soft_delete_days
  purge_protection_enabled   = false

  tags = {
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}

# --------------------------------------------------
# User Assigned Managed Identity
# --------------------------------------------------

resource "azurerm_user_assigned_identity" "keyvault_reader" {
  name                = var.identity_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name

  tags = {
    Environment = "Learning"
    ManagedBy   = "Terraform"
    Purpose     = "AKS Key Vault Access"
  }
}

# --------------------------------------------------
# Key Vault Secrets User Role Assignment
# --------------------------------------------------

resource "azurerm_role_assignment" "keyvault_reader" {
  scope                = azurerm_key_vault.docker.id
  role_definition_name = "Key Vault Secrets User"

  principal_id   = azurerm_user_assigned_identity.keyvault_reader.principal_id
  principal_type = "ServicePrincipal"
}

# --------------------------------------------------
# Federated Identity Credential
# --------------------------------------------------

resource "azurerm_federated_identity_credential" "aks" {
  name = "fic-aks-external-secrets"

  user_assigned_identity_id = azurerm_user_assigned_identity.keyvault_reader.id

  issuer = azurerm_kubernetes_cluster.main.oidc_issuer_url

  subject = "system:serviceaccount:${var.kubernetes_namespace}:${var.kubernetes_service_account}"

  audience = [
    "api://AzureADTokenExchange"
  ]
}
