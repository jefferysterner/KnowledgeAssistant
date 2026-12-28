#Requires -Version 7
<#
.SYNOPSIS
  Creates the Terraform remote-state backend (resource group, storage account, blob
  container) and grants the signed-in user data-plane access. Run once, before the
  first `terraform init`. Idempotent: safe to re-run.
#>
$ErrorActionPreference = 'Stop'

$location  = 'eastus'
$stateRg   = 'rg-ka-tfstate'
$storage   = 'stkadev'
$container = 'tfstate'

az group create --name $stateRg --location $location --output none

az storage account create `
  --name $storage --resource-group $stateRg --location $location `
  --sku Standard_LRS --kind StorageV2 `
  --min-tls-version TLS1_2 --allow-blob-public-access false --output none

# Data-plane access via AAD (no account keys), matching use_azuread_auth in the backend.
$acctId = az storage account show --name $storage --resource-group $stateRg --query id -o tsv
$me     = az ad signed-in-user show --query id -o tsv
az role assignment create --assignee $me --role 'Storage Blob Data Contributor' --scope $acctId --output none

Write-Host 'Waiting for role assignment to propagate...'
Start-Sleep -Seconds 30

az storage container create --name $container --account-name $storage --auth-mode login --output none

Write-Host "State backend ready: $storage/$container in $stateRg"
