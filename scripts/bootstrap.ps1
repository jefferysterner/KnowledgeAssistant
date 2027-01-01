#Requires -Version 7
<#
.SYNOPSIS
  One-time Azure bootstrap for the GitHub Actions deploy loop. Run once by an owner.
  Creates the two things Terraform can't create for itself - its remote-state backend
  and the identity it authenticates as - then registers the resource providers it uses.
  Everything else (the app resource group and its contents) is owned by Terraform.
  Idempotent where Azure allows. Prints the repo-variable values at the end.
#>
$ErrorActionPreference = 'Stop'

$location  = 'eastus'
$subId     = 'dc36c9e7-f92b-400c-bc8e-5b73660e19a1'
$stateRg   = 'rg-ka-tfstate'
$storage   = 'stkadev'
$container = 'tfstate'
$appName   = 'sp-ka-github'
$repo      = 'jefferysterner/KnowledgeAssistant'
$issuer    = 'https://token.actions.githubusercontent.com'

# --- Terraform remote-state backend (must exist before `terraform init`) ---
az group create --name $stateRg --location $location --output none
az storage account create `
  --name $storage --resource-group $stateRg --location $location `
  --sku Standard_LRS --kind StorageV2 `
  --min-tls-version TLS1_2 --allow-blob-public-access false --output none

$acctId = az storage account show --name $storage --resource-group $stateRg --query id -o tsv
$me     = az ad signed-in-user show --query id -o tsv
az role assignment create --assignee $me --role 'Storage Blob Data Contributor' --scope $acctId --output none

Write-Host 'Waiting for role assignment to propagate...'
Start-Sleep -Seconds 30
az storage container create --name $container --account-name $storage --auth-mode login --output none

# --- Resource providers Terraform deploys (subscription-level, done by the owner) ---
foreach ($p in 'Microsoft.App', 'Microsoft.OperationalInsights', 'Microsoft.Insights', 'Microsoft.Storage') {
  az provider register --namespace $p --output none
}

# --- Deploy identity: Entra app + GitHub OIDC federated credentials, no stored secret ---
$appId = az ad app create --display-name $appName --query appId -o tsv
az ad sp create --id $appId --output none 2>$null
Start-Sleep -Seconds 15 # let the service principal replicate

foreach ($fic in @(
    @{ name = 'github-main'; subject = "repo:${repo}:ref:refs/heads/main" },
    @{ name = 'github-pr'; subject = "repo:${repo}:pull_request" }
  )) {
  $json = @{ name = $fic.name; issuer = $issuer; subject = $fic.subject; audiences = @('api://AzureADTokenExchange') } | ConvertTo-Json -Compress
  $tmp = New-TemporaryFile
  Set-Content -Path $tmp -Value $json -Encoding utf8
  az ad app federated-credential create --id $appId --parameters "@$tmp" --output none
  Remove-Item $tmp
}

Start-Sleep -Seconds 10
# Contributor at subscription scope so Terraform can create the app resource group,
# plus data-plane access to the state storage (backend uses AAD, not account keys).
az role assignment create --assignee $appId --role Contributor --scope "/subscriptions/$subId" --output none
az role assignment create --assignee $appId --role 'Storage Blob Data Contributor' --scope $acctId --output none

$tenantId = az account show --query tenantId -o tsv
Write-Host ''
Write-Host 'Set these as GitHub repository variables (gh variable set NAME -b VALUE):'
Write-Host "AZURE_CLIENT_ID=$appId"
Write-Host "AZURE_TENANT_ID=$tenantId"
Write-Host "AZURE_SUBSCRIPTION_ID=$subId"
