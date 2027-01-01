# Terraform Lifecycle Meta-Arguments (Azure Production)
# Protect your production Azure infrastructure from accidental destruction, downtime, and config overwrites.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "random_id" "suffix" {
  byte_length = 3
}

resource "azurerm_resource_group" "prod" {
  name     = "rg-prod-lifecycle"
  location = "Central India"
}

variable "sql_admin_password" {
  type      = string
  sensitive = true
}

resource "azurerm_mssql_server" "prod" {
  name                         = "sql-prod-${random_id.suffix.hex}"
  resource_group_name          = azurerm_resource_group.prod.name
  location                     = azurerm_resource_group.prod.location
  version                      = "12.0"
  administrator_login          = "sqladminuser"
  administrator_login_password = var.sql_admin_password
}

# 1. prevent_destroy — blocks accidental destroy/replace
resource "azurerm_mssql_database" "prod_db" {
  name      = "sqldb-prod-core"
  server_id = azurerm_mssql_server.prod.id

  lifecycle {
    prevent_destroy = true
  }
}

# 2. create_before_destroy — creates new resource before deleting old
# Tip: Use unique naming (e.g. random_id) to avoid Azure name collisions!
resource "azurerm_public_ip" "app_pip" {
  name                = "pip-app-${random_id.suffix.hex}"
  resource_group_name = azurerm_resource_group.prod.name
  location            = azurerm_resource_group.prod.location
  allocation_method   = "Static"

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_service_plan" "prod" {
  name                = "asp-prod-api"
  resource_group_name = azurerm_resource_group.prod.name
  location            = azurerm_resource_group.prod.location
  os_type             = "Linux"
  sku_name            = "P1v3"
}

# 3. ignore_changes — ignore Azure Policy tags or autoscale capacity
resource "azurerm_linux_web_app" "api" {
  name                = "app-prod-api-${random_id.suffix.hex}"
  resource_group_name = azurerm_resource_group.prod.name
  location            = azurerm_resource_group.prod.location
  service_plan_id     = azurerm_service_plan.prod.id

  site_config {}

  lifecycle {
    ignore_changes = [
      tags,
    ]
  }
}

resource "azurerm_network_security_group" "app_nsg" {
  name                = "nsg-prod-app"
  resource_group_name = azurerm_resource_group.prod.name
  location            = azurerm_resource_group.prod.location
}

# 4. replace_triggered_by — rebuild dependent resource when NSG rules change
# (Attach to your VM / NIC block in production)
# lifecycle {
#   replace_triggered_by = [
#     azurerm_network_security_group.app_nsg.security_rule,
#   ]
# }
