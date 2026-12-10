$ErrorActionPreference = 'Stop'

function Invoke-CheckedCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Command,
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    & $Command @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE."
    }
}

$resourceGroup = Read-Host 'Enter Resource Group name'
if ([string]::IsNullOrWhiteSpace($resourceGroup)) {
    throw 'Resource Group name is required.'
}

$aksName = if ($env:AKS) { $env:AKS } else { 'KodeKloud' }
$repoRoot = Split-Path -Parent $PSScriptRoot
$certManagerValues = Join-Path $repoRoot 'deploy\cert-manager-values.yaml'
$traefikChart = Join-Path $repoRoot 'deploy\charts\traefik'
$todoChart = Join-Path $repoRoot 'deploy\charts\todo-app'

$helmUpgradeHelp = (& helm upgrade --help 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) {
    throw 'Unable to inspect Helm upgrade options.'
}
if ($helmUpgradeHelp -notmatch '--take-ownership') {
    throw 'Helm 3.17 or newer is required to adopt the existing Kubernetes resources.'
}

Invoke-CheckedCommand helm @('repo', 'add', 'jetstack', 'https://charts.jetstack.io', '--force-update')
Invoke-CheckedCommand helm @('repo', 'update', 'jetstack')

Invoke-CheckedCommand helm @(
    'upgrade', '--install', 'cert-manager', 'jetstack/cert-manager',
    '--namespace', 'cert-manager', '--create-namespace',
    '--version', 'v1.21.3', '--values', $certManagerValues,
    '--take-ownership', '--wait', '--timeout', '10m'
)

Invoke-CheckedCommand helm @(
    'upgrade', '--install', 'traefik', $traefikChart,
    '--namespace', 'traefik', '--create-namespace',
    '--take-ownership', '--wait', '--timeout', '5m'
)

Invoke-CheckedCommand helm @(
    'upgrade', '--install', 'todo-app', $todoChart,
    '--namespace', 'todo-app', '--create-namespace',
    '--take-ownership', '--wait', '--timeout', '5m'
)

$serviceIp = ''
for ($attempt = 0; $attempt -lt 60; $attempt++) {
    $serviceIp = (& kubectl get service traefik --namespace traefik `
        --output 'jsonpath={.status.loadBalancer.ingress[0].ip}' 2>&1 | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) {
        throw 'Unable to read the Traefik LoadBalancer IP.'
    }
    if (-not [string]::IsNullOrWhiteSpace($serviceIp)) {
        break
    }
    Start-Sleep -Seconds 5
}

if ([string]::IsNullOrWhiteSpace($serviceIp)) {
    throw 'Traefik LoadBalancer did not receive a public IP within 5 minutes.'
}

$nodeResourceGroup = (& az aks show --resource-group $resourceGroup --name $aksName `
    --query nodeResourceGroup --output tsv 2>&1 | Out-String).Trim()
if ($LASTEXITCODE -ne 0) {
    throw 'Unable to retrieve the AKS node resource group.'
}

Invoke-CheckedCommand az @(
    'network', 'public-ip', 'list', '--resource-group', $nodeResourceGroup,
    '--query', "[?ipAddress=='$serviceIp'].dnsSettings.fqdn", '--output', 'tsv'
)
