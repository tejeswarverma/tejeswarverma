# LOOP — Terraform `count` vs `for_each` (Azure)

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

# 1. Conditional Toggle (`count`)
# Use `count` only when resources are 100% identical or for a boolean toggle:
variable "enable_rg" {
  type    = bool
  default = true
}

resource "azurerm_resource_group" "toggle" {
  count    = var.enable_rg ? 1 : 0
  name     = "rg-demo-toggle"
  location = "Central India"
}

# 2. Safe Key-Based (`for_each` + `toset()`)
# Avoids index-shift disasters when removing an item from the middle:
variable "rg_names" {
  type    = list(string)
  default = ["rg-dev", "rg-qa", "rg-prod"]
}

resource "azurerm_resource_group" "safe" {
  for_each = toset(var.rg_names)
  name     = each.key
  location = "Central India"
}

# 3. Map-Based `for_each` (Production Recommended)
# Supports per-environment regions and custom tags:
variable "rg_map" {
  type = map(object({
    location = string
    env      = string
    owner    = string
  }))
  default = {
    rg-dev  = { location = "Central India", env = "dev",  owner = "team-dev" }
    rg-qa   = { location = "East US",       env = "qa",   owner = "team-qa" }
    rg-prod = { location = "South India",   env = "prod", owner = "team-ops" }
  }
}

resource "azurerm_resource_group" "multi" {
  for_each = var.rg_map
  name     = each.key
  location = each.value.location
  tags = {
    env   = each.value.env
    owner = each.value.owner
  }
}

# Run:
#   terraform init
#   terraform validate
#   terraform plan
