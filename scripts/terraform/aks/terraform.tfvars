
subscription_id     = "a2b28c85-1948-4263-90ca-bade2bac4df4"
resource_group_name = "kml_rg_main-0320ab15c81e4fe8"

location = "eastus"

# AKS
cluster_name       = "KodeKloud"
dns_prefix         = "KodeKloud-dns"
kubernetes_version = "1.35.0"

nodepool_name = "agentpool"
node_vm_size  = "Standard_D2s_v3"
node_count    = 1
min_nodes     = 1
max_nodes     = 2

os_disk_size_gb = 128
max_pods        = 110

availability_zones = ["1", "2", "3"]

# Networking
network_plugin      = "azure"
network_plugin_mode = "overlay"
network_data_plane  = "azure"

pod_cidr       = "10.244.0.0/16"
service_cidr   = "10.0.0.0/16"
dns_service_ip = "10.0.0.10"

outbound_type     = "loadBalancer"
outbound_ip_count = 1

# Key Vault
keyvault_name             = "docker-akv"
keyvault_soft_delete_days = 7

# Managed Identity
identity_name = "uami-aks-kv-reader"

# Workload Identity / ESO
kubernetes_namespace       = "traefik"
kubernetes_service_account = "todo-secrets-sa"
