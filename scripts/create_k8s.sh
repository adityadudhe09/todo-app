#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/../.env"
RESOURCE_GROUP_OVERRIDE="${RESOURCE_GROUP-}"
if [[ -f "$ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$ENV_FILE"
fi
RESOURCE_GROUP="${RESOURCE_GROUP_OVERRIDE:-${RESOURCE_GROUP:-}}"
unset RESOURCE_GROUP_OVERRIDE

# ============================================================
# Subscription / environment-specific variables
# Override these by exporting environment variables before run.
# ============================================================

SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-$(az account show --query id -o tsv)}"

if [[ -z "$RESOURCE_GROUP" ]]; then
    read -r -p "Enter Resource Group name: " RESOURCE_GROUP
fi
if [[ -z "$RESOURCE_GROUP" ]]; then
    printf 'ERROR: RESOURCE_GROUP is required.\n' >&2
    exit 1
fi
echo "Using Resource Group: $RESOURCE_GROUP"

LOCATION="${LOCATION:-eastus}"

CLUSTER_NAME="${CLUSTER_NAME:-KodeKloud}"
DNS_PREFIX="${DNS_PREFIX:-KodeKloud-dns}"

# Kubernetes
KUBERNETES_VERSION="${KUBERNETES_VERSION:-1.35.0}"

# System node pool
NODEPOOL_NAME="${NODEPOOL_NAME:-agentpool}"
NODE_VM_SIZE="${NODE_VM_SIZE:-Standard_D2s_v3}"
NODE_COUNT="${NODE_COUNT:-1}"
MIN_NODES="${MIN_NODES:-1}"
MAX_NODES="${MAX_NODES:-2}"
OS_DISK_SIZE_GB="${OS_DISK_SIZE_GB:-128}"
MAX_PODS="${MAX_PODS:-110}"

# Networking
NETWORK_PLUGIN="${NETWORK_PLUGIN:-azure}"
NETWORK_PLUGIN_MODE="${NETWORK_PLUGIN_MODE:-overlay}"
NETWORK_DATAPLANE="${NETWORK_DATAPLANE:-azure}"
NETWORK_POLICY="${NETWORK_POLICY:-none}"

POD_CIDR="${POD_CIDR:-10.244.0.0/16}"
SERVICE_CIDR="${SERVICE_CIDR:-10.0.0.0/16}"
DNS_SERVICE_IP="${DNS_SERVICE_IP:-10.0.0.10}"

OUTBOUND_TYPE="${OUTBOUND_TYPE:-loadBalancer}"
OUTBOUND_IP_COUNT="${OUTBOUND_IP_COUNT:-1}"

# Availability zones
ZONES="${ZONES:-1 2 3}"

# ============================================================
# Pre-checks
# ============================================================

if ! command -v az >/dev/null 2>&1; then
    echo "ERROR: Azure CLI (az) is not installed."
    exit 1
fi

if ! az account show >/dev/null 2>&1; then
    echo "ERROR: Please login to Azure first: az login"
    exit 1
fi

echo "Using subscription: ${SUBSCRIPTION_ID}"

az account set --subscription "${SUBSCRIPTION_ID}"

# Verify requested Kubernetes version is available in the region.

echo "Checking Kubernetes version availability..."

AVAILABLE_VERSIONS_JSON=$(az aks get-versions \
    --location "${LOCATION}" \
    --output json)

AVAILABLE_VERSION=$(echo "${AVAILABLE_VERSIONS_JSON}" \
    | jq -r '.values[].patchVersions | keys[]' \
    | grep -Fx "${KUBERNETES_VERSION}" || true)

if [[ -z "${AVAILABLE_VERSION}" ]]; then
    echo "ERROR: Kubernetes ${KUBERNETES_VERSION} is unavailable in ${LOCATION}."

    echo "Available versions:"
    echo "${AVAILABLE_VERSIONS_JSON}" \
        | jq -r '.values[].patchVersions | keys[]'

    exit 1
fi

echo "SUCCESS: Kubernetes ${AVAILABLE_VERSION} is available."
# ============================================================
# Create resource group if it does not exist
# ============================================================

if ! az group exists \
    --name "${RESOURCE_GROUP}" \
    --query "value" \
    --output tsv | grep -q true; then

    echo "Resource group: ${RESOURCE_GROUP} exists"
fi

# ============================================================
# Create AKS cluster
# ============================================================


echo "Creating AKS cluster: ${CLUSTER_NAME}"

az aks create \
    --resource-group "${RESOURCE_GROUP}" \
    --name "${CLUSTER_NAME}" \
    --location "${LOCATION}" \
    --dns-name-prefix "${DNS_PREFIX}" \
    --kubernetes-version "${KUBERNETES_VERSION}" \
    \
    --enable-managed-identity \
    \
    --nodepool-name "${NODEPOOL_NAME}" \
    --node-count "${NODE_COUNT}" \
    --node-vm-size "${NODE_VM_SIZE}" \
    --node-osdisk-size "${OS_DISK_SIZE_GB}" \
    --node-osdisk-type Managed \
    --os-sku Ubuntu \
    --max-pods "${MAX_PODS}" \
    --zones ${ZONES} \
    \
    --enable-cluster-autoscaler \
    --min-count "${MIN_NODES}" \
    --max-count "${MAX_NODES}" \
    \
    --network-plugin "${NETWORK_PLUGIN}" \
    --network-plugin-mode "${NETWORK_PLUGIN_MODE}" \
    --network-dataplane "${NETWORK_DATAPLANE}" \
    --network-policy "${NETWORK_POLICY}" \
    --pod-cidr "${POD_CIDR}" \
    --service-cidr "${SERVICE_CIDR}" \
    --dns-service-ip "${DNS_SERVICE_IP}" \
    \
    --load-balancer-sku standard \
    --load-balancer-managed-outbound-ip-count "${OUTBOUND_IP_COUNT}" \
    --load-balancer-backend-pool-type nodeIPConfiguration \
    --outbound-type "${OUTBOUND_TYPE}" \
    \
    --enable-oidc-issuer \
    --enable-workload-identity \
    \
    --auto-upgrade-channel none \
    --node-os-upgrade-channel NodeImage \
    --k8s-support-plan KubernetesOfficial \
    --tier free \
    --output table
#==============================================================
# Configure kubectl
# ============================================================

echo "Getting AKS credentials..."

az aks get-credentials \
    --resource-group "${RESOURCE_GROUP}" \
    --name "${CLUSTER_NAME}" \
    --overwrite-existing

echo "AKS cluster creation completed."

az aks get-credentials --resource-group ${RESOURCE_GROUP} --name KodeKloud --overwrite-existing

kubectl create namespace todo-app
kubectl config set-context --current --namespace=todo-app

sleep 30

kubectl get nodes -o wide

