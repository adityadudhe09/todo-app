read -p "Enter Resource Group name: " RESOURCE_GROUP
echo "Using Resource Group: $RESOURCE_GROUP"

echo "Creating AKV...."
az keyvault create \
  --name "docker-akv" \
  --resource-group $RESOURCE_GROUP \
  --location "eastus" \
  --sku standard \
  --enable-rbac-authorization true \
  --retention-days 7

for ((i=60; i>0; i-=10)); do
    echo "Waiting... $i seconds remaining"
    sleep 10
done

echo "Creating docker secret...."
read -p "Enter Docker UserName: " Docker_Username
echo "Using DockerUsername: $Docker_Username"

read -p "Enter DockerPAT: " Docker_PAT

az keyvault secret set --vault-name docker-akv --name "dockerhub-user" --value $Docker_Username
az keyvault secret set --vault-name docker-akv --name "dockerhub-pat" --value $Docker_PAT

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