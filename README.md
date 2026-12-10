# todo-app

## Deploy to AKS with Helm

The Todo application and Traefik are maintained as local Helm charts. cert-manager
is installed from the official Jetstack chart with its CRDs enabled. The deploy
script expects the AKS cluster to be the current `kubectl` context and requires
Helm 3.17 or newer to adopt resources previously applied from manifests.

From PowerShell at the repository root:

```powershell
.\scripts\deploy_aks.ps1
```

Set the `AKS` environment variable before running the script to override the
default cluster name (`KodeKloud`). After deployment, check the releases and
certificate status:

```powershell
helm list --all-namespaces
kubectl get clusterissuer letsencrypt-prod
kubectl get certificate,challenge -n todo-app
```