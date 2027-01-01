# GRAPH — Implicit vs Explicit Dependencies (`depends_on`)

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "vm_identity_id" {
  type        = string
  description = "Object/Principal ID of the VM Managed Identity"
  default     = "00000000-0000-0000-0000-000000000000"
}

# 1. Implicit Dependency (Preferred — Automatic Graph)
# Terraform automatically detects that `rg` must be created before `vnet`
# because `vnet` references `azurerm_resource_group.rg.name` and `.location`:
resource "azurerm_resource_group" "rg" {
  name     = "rg-app-prod"
  location = "Central India"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-main"
  address_space       = ["10.0.0.0/16"]
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

# 2. Explicit Dependency (`depends_on` — Manual Ordering)
# Use `depends_on` ONLY when there is no direct attribute reference,
# e.g., an Azure VM needing an IAM Role Assignment ready before boot:
resource "azurerm_role_assignment" "vm_role" {
  scope                = azurerm_resource_group.rg.id
  role_definition_name = "Reader"
  principal_id         = var.vm_identity_id
}

# Example VM snippet (add network_interface_ids & os_disk before apply):
# resource "azurerm_linux_virtual_machine" "vm" {
#   name                = "vm-app-01"
#   resource_group_name = azurerm_resource_group.rg.name
#   location            = azurerm_resource_group.rg.location
#   size                = "Standard_B2s"
#   depends_on          = [azurerm_role_assignment.vm_role]
# }

# Interview Rule:
# - Direct attribute reference -> Implicit (faster, cleaner, preferred)
# - No attribute reference     -> Explicit `depends_on = [...]` (use sparingly!)
