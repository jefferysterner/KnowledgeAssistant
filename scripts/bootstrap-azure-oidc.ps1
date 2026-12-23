#Requires -Version 7
<#
.SYNOPSIS
  Creates an Entra app registration with GitHub OIDC federated credentials and the role
  assignments GitHub Actions needs to deploy to Azure with no stored secrets. Run once.
  Prints the AZURE_CLIENT_ID / TENANT_ID / SUBSCRIPTION_ID values to set as repo variables.
#>
$ErrorActionPreference = 'Stop'

$appName = 'sp-ka-github'
$repo    = 'jefferysterner/KnowledgeAssistant'
$subId   = 'dc36c9e7-f92b-400c-bc8e-5b73660e19a1'
$stateRg = 'rg-ka-tfstate'
$storage = 'stkadev'
$issuer  = 'https://token.actions.githubusercontent.com'

$appId = az ad app create --display-name $appName --query appId -o tsv
az ad sp create --id $appId --output none 2>$null
Start-Sleep -Seconds 15 # let the service principal replicate

# Federated credentials: pushes to main, and pull_request runs.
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
# Contributor at subscription scope so Terraform can create the app resource group.
az role assignment create --assignee $appId --role Contributor --scope "/subscriptions/$subId" --output none
# Data-plane access to the state storage (backend uses AAD, not account keys).
$acctId = az storage account show --name $storage --resource-group $stateRg --query id -o tsv
az role assignment create --assignee $appId --role 'Storage Blob Data Contributor' --scope $acctId --output none

$tenantId = az account show --query tenantId -o tsv
Write-Host ''
Write-Host 'Set these as GitHub repository variables (gh variable set NAME -b VALUE):'
Write-Host "AZURE_CLIENT_ID=$appId"
Write-Host "AZURE_TENANT_ID=$tenantId"
Write-Host "AZURE_SUBSCRIPTION_ID=$subId"
