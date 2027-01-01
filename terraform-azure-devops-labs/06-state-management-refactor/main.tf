# Terraform State Management — Safe Refactoring Example (Azure)
# Illustrative configuration demonstrating `moved` blocks and remote backend safety.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }

  # Always use a secure remote backend with state locking & versioning in production
  # backend "azurerm" {
  #   resource_group_name  = "rg-tfstate"
  #   storage_account_name = "sttfstateprod"
  #   container_name       = "tfstate"
  #   key                  = "refactor-demo.tfstate"
  #   use_azuread_auth     = true
  # }
}

provider "azurerm" {
  features {}
}

# Declarative refactor: safely updates state address without recreating the Azure RG
moved {
  from = azurerm_resource_group.old
  to   = azurerm_resource_group.new
}

resource "azurerm_resource_group" "new" {
  name     = "rg-prod-core"
  location = "Central India"

  tags = {
    environment = "production"
    managed_by  = "terraform"
  }
}
