terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # The state file is stored in Azure Storage, not on a laptop.
  # scripts/create-state-storage.sh creates this storage account.
  backend "azurerm" {
    resource_group_name  = "muad-aladl-tfstate-rg"
    storage_account_name = "tfstatemuad3719"
    container_name       = "tfstate"
    key                  = "final.tfstate"
  }
}

provider "azurerm" {
  features {}
}
