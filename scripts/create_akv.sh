#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/../.env"

RESOURCE_GROUP_OVERRIDE="${RESOURCE_GROUP-}"
DOCKER_USERNAME_OVERRIDE="${DOCKER_USERNAME-}"
DOCKER_PAT_OVERRIDE="${DOCKER_PAT-}"
if [[ -f "$ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$ENV_FILE"
fi
RESOURCE_GROUP="${RESOURCE_GROUP_OVERRIDE:-${RESOURCE_GROUP:-}}"
DOCKER_USERNAME="${DOCKER_USERNAME_OVERRIDE:-${DOCKER_USERNAME:-}}"
DOCKER_PAT="${DOCKER_PAT_OVERRIDE:-${DOCKER_PAT:-}}"
unset RESOURCE_GROUP_OVERRIDE DOCKER_USERNAME_OVERRIDE DOCKER_PAT_OVERRIDE

if [[ -z "$RESOURCE_GROUP" ]]; then
    read -r -p "Enter Resource Group name: " RESOURCE_GROUP
fi
if [[ -z "$RESOURCE_GROUP" ]]; then
    printf 'ERROR: RESOURCE_GROUP is required.\n' >&2
    exit 1
fi

echo "Using Resource Group: $RESOURCE_GROUP"

echo "Creating AKV...."
az keyvault create \
  --name "docker-akv" \
  --resource-group "$RESOURCE_GROUP" \
  --location "eastus" \
  --sku standard \
  --enable-rbac-authorization true \
  --retention-days 7

for ((i=60; i>0; i-=10)); do
    echo "Waiting... $i seconds remaining"
    sleep 10
done

echo "Creating docker secret...."
if [[ -z "$DOCKER_USERNAME" ]]; then
    read -r -p "Enter Docker UserName: " DOCKER_USERNAME
fi
if [[ -z "$DOCKER_USERNAME" ]]; then
    printf 'ERROR: DOCKER_USERNAME is required.\n' >&2
    exit 1
fi

if [[ -z "$DOCKER_PAT" ]]; then
    read -r -s -p "Enter Docker PAT: " DOCKER_PAT
    printf '\n'
fi
if [[ -z "$DOCKER_PAT" ]]; then
    printf 'ERROR: DOCKER_PAT is required.\n' >&2
    exit 1
fi

az keyvault secret set --vault-name docker-akv --name "dockerhub-user" --value "$DOCKER_USERNAME"
az keyvault secret set --vault-name docker-akv --name "dockerhub-pat" --value "$DOCKER_PAT"

echo "Fetching credentials from vault...."
DOCKER_USER=$(az keyvault secret show --vault-name docker-akv --name "dockerhub-user"  --query "value" -o tsv)
DOCKER_PAT=$(az keyvault secret show --vault-name docker-akv --name "dockerhub-pat" --query "value" -o tsv)

echo "Authenticating Docker hub...."
echo "$DOCKER_PAT" | docker login -u "$DOCKER_USER" --password-stdin

echo "Creating secret in todo-app namespace"
kubectl create secret docker-registry dockerhub-secret \
  --namespace todo-app \
  --docker-server=https://docker.io \
  --docker-username="$DOCKER_USER" \
  --docker-password="$DOCKER_PAT"