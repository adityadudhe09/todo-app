# todo-app

## Deploy to AKS with Helm

The Todo application and Traefik are packaged together in the
`deploy/charts/todo-app` Helm chart. The Go script installs cert-manager from
the official Jetstack chart into the same pre-created namespace.

The app, Traefik, cert-manager controller, namespaced `Issuer`, `Certificate`,
and TLS Secret can all use the `todo-app` namespace. Kubernetes CRDs,
`ClusterRole`/`ClusterRoleBinding`, and `IngressClass` are cluster-scoped by
design and cannot be placed in a namespace.

### Local script configuration

The `scripts/create_akv.sh` and `scripts/create_k8s.sh` scripts load a
shell-compatible `.env` file from the repository root when present.
`create_k8s.sh` uses `RESOURCE_GROUP`; `create_akv.sh` uses `RESOURCE_GROUP`,
`DOCKER_USERNAME`, and `DOCKER_PAT`. Missing values are prompted for, and
exported environment variables take precedence. Keep `.env` untracked and quote
values that contain shell-special characters.

### Deployment order

1. Create the AKS cluster with `scripts/create_k8s.sh` (skip this if it already exists).
2. Create the shared namespace outside Helm:

   ```powershell
   kubectl create namespace todo-app
   ```

   Skip this if the namespace already exists.

3. Sign in to Azure and select the AKS cluster as the active `kubectl` context:

   ```powershell
   az login
   az aks get-credentials --resource-group "<resource-group>" --name "<cluster-name>" --overwrite-existing
   kubectl get nodes
   ```

4. If cert-manager is not already installed in `todo-app`, run the Go script
   from the repository root. The intended AKS cluster must be the current
   `kubectl` context. The script requires the namespace to exist and does not
   create it. Helm 3.17 or newer is required to adopt existing resources.

   ```powershell
   go run .\scripts\deploy_aks.go
   ```

5. Install the combined Traefik and Todo chart:

   ```powershell
   helm upgrade --install todo-app deploy/charts/todo-app --namespace todo-app --wait --timeout 10m
   ```

The AKS system-assigned identity remains for Azure infrastructure operations.
The Todo pod uses the `default` ServiceAccount in `todo-app`, with its
Kubernetes API token automount disabled. Existing Terraform-managed Key Vault
and user-assigned identity resources are unchanged and are not used by this
deployment.

**Migration warning:** Existing Helm releases in `cert-manager`,
`traefik`, and `todo-app` namespaces are not moved by changing these chart
files. Do not run the new deployment commands against those releases until
their resources and Helm ownership have been migrated deliberately. Moving
Traefik can also change its LoadBalancer IP; verify the address and update DNS
if it changes.

### Kubernetes Secrets

The chart accepts names of Secrets created separately in namespace `todo-app`;
Secret values are not stored in Helm values or committed to the repository.
Create the namespace and required Secret objects before installing the chart.
Put only Secret names in a separate non-secret Helm values file and pass it
with `-f`.

- If the Docker Hub image is private, create a `kubernetes.io/dockerconfigjson`
  Secret named `dockerhub-auth`, then reference it with `imagePullSecrets`.
  If the image is public, no pull Secret is needed.
- For the optional MySQL backend, create a Secret containing `MYSQL_HOST`,
  `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DB`, then reference it with
  `envFromSecrets`. Without those variables, the app continues to use SQLite.
- cert-manager creates the `dezignify-tls` Kubernetes Secret for Traefik; this
  TLS flow does not use Key Vault.

Example values for referencing existing Secrets (not their contents):

```yaml
imagePullSecrets:
  - name: dockerhub-auth

envFromSecrets:
  - todo-app-database
```

After installation, point the domain configured in the chart to Traefik's
public IP, then check:

```powershell
helm list --all-namespaces
kubectl get services -n todo-app
kubectl get issuer letsencrypt-prod -n todo-app
kubectl get certificate,challenge -n todo-app
```
