# STATE — Terraform State Management & Safe Refactoring (Azure)

Safely rename Terraform resources or refactor into modules **without recreating live Azure infrastructure**.

## Scenario
You rename `azurerm_resource_group.old` to `azurerm_resource_group.new` (or move it into a module). Without updating state, `terraform plan` proposes **destroying** the existing Resource Group and **creating** a new one.

---

## 1. Inspect Current State
```bash
# List all tracked resource addresses
terraform state list

# Inspect attributes of a specific resource in state
terraform state show azurerm_resource_group.old
```

## 2. Option A — Imperative CLI (`terraform state mv`)
1. Update the resource block name in `main.tf` from `old` to `new`:
```hcl
resource "azurerm_resource_group" "new" {
  name     = "rg-prod-core"
  location = "Central India"
}
```
2. Move the state mapping to match the new address:
```bash
terraform state mv azurerm_resource_group.old azurerm_resource_group.new
```
3. Verify:
```bash
terraform plan
# Expected for a pure address refactor (assuming no unrelated changes or drift):
# No changes. Your infrastructure matches the configuration.
```

## 3. Option B — Declarative `moved` Block (Terraform 1.1+ Recommended for Teams)
Keep refactoring tracked in Git, Pull Requests, and CI/CD pipelines:
```hcl
moved {
  from = azurerm_resource_group.old
  to   = azurerm_resource_group.new
}

resource "azurerm_resource_group" "new" {
  name     = "rg-prod-core"
  location = "Central India"
}
```

## 4. Untrack Without Deleting Azure Resource (`terraform state rm`)
```bash
terraform state rm azurerm_resource_group.old
```
> **Warning:** This removes the binding from Terraform state **without deleting the actual Azure resource**. If the `resource` block remains in your `.tf` files, the next `terraform plan` will propose creating it again!

## 5. Production Safety Checklist
- Use a secure remote backend (e.g., Azure Storage with `use_azuread_auth = true`)
- Enable Blob versioning & soft delete for state recovery
- Ensure state locking is active to prevent concurrent operations
- Coordinate state changes with your team and review `terraform plan` before Apply
- Never manually edit the state JSON file as a routine practice
