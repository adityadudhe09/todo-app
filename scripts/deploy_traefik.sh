read -p "Enter Resource Group name: " RG
echo "Using Resource Group: $RG"
AKS="KodeKloud"


helm upgrade --install traefik traefik/traefik \
  --namespace todo-app \
  --values deploy/traefik-values.yaml

kubectl get svc -w

for ((i=60; i>0; i-=10)); do
    echo "Waiting... $i seconds remaining"
    sleep 10
done

kubectl get svc -w

IP=$(kubectl get svc traefik \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

NODE_RG=$(az aks show -g "$RG" -n "$AKS" \
  --query nodeResourceGroup -o tsv)

az network public-ip list -g "$NODE_RG" \
  --query "[?ipAddress=='$IP'].dnsSettings.fqdn" -o tsv


