terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Remote state in Azure Storage. Bootstrapped once by scripts/bootstrap-tfstate.ps1.
  # Auth is via AAD (az login locally, OIDC in the pipeline) rather than account keys.
  backend "azurerm" {
    resource_group_name  = "rg-ka-tfstate"
    storage_account_name = "stkadev"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
