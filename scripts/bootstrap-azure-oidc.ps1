#Requires -Version 7
<#
.SYNOPSIS
  One-time Azure bootstrap for GitHub Actions deploys. Creates the app resource group,
  registers the resource providers Terraform needs, and creates an Entra app registration
  with GitHub OIDC federated credentials scoped to just that resource group (plus the
  state storage) - no subscription-scope rights, no stored secrets.
  Prints the AZURE_CLIENT_ID / TENANT_ID / SUBSCRIPTION_ID values for repo variables.
#>
$ErrorActionPreference = 'Stop'

$appName  = 'sp-ka-github'
$repo     = 'jefferysterner/KnowledgeAssistant'
$subId    = 'dc36c9e7-f92b-400c-bc8e-5b73660e19a1'
$location = 'eastus'
$appRg    = 'rg-ka-dev'
$stateRg  = 'rg-ka-tfstate'
$storage  = 'stkadev'
$issuer   = 'https://token.actions.githubusercontent.com'

# Resource group Terraform deploys into (owned outside TF so the identity can be RG-scoped).
az group create --name $appRg --location $location --output none

# Subscription-level provider registration (done by the owner, so the identity needs no such right).
foreach ($p in 'Microsoft.App', 'Microsoft.OperationalInsights', 'Microsoft.Insights', 'Microsoft.Storage') {
  az provider register --namespace $p --output none
}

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
# Least privilege: Contributor only on the app resource group, plus state-storage data access.
az role assignment create --assignee $appId --role Contributor --scope "/subscriptions/$subId/resourceGroups/$appRg" --output none
$acctId = az storage account show --name $storage --resource-group $stateRg --query id -o tsv
az role assignment create --assignee $appId --role 'Storage Blob Data Contributor' --scope $acctId --output none

$tenantId = az account show --query tenantId -o tsv
Write-Host ''
Write-Host 'Set these as GitHub repository variables (gh variable set NAME -b VALUE):'
Write-Host "AZURE_CLIENT_ID=$appId"
Write-Host "AZURE_TENANT_ID=$tenantId"
Write-Host "AZURE_SUBSCRIPTION_ID=$subId"
