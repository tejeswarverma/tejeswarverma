# DRIFT — Scheduled Automated Drift Detection (Azure DevOps)

This pipeline runs `terraform plan -detailed-exitcode` on a nightly schedule to detect Azure Infrastructure Drift before morning.

## Exit Codes
- `0` -> No drift (live Azure matches Terraform code & state)
- `1` -> Terraform error (init/auth/syntax issue)
- `2` -> **Drift detected!** Fails/alerts the team so you can review and remediate safely.

## Prerequisites in Your Repo & Azure DevOps
1. Place your Terraform files inside `environments/prod/` (or update `cd environments/prod` in `drift-check-pipeline.yml`).
2. Create an Azure DevOps Variable Group named `terraform-common-vg` (or pass your Azure Service Connection / OIDC variables: `ARM_CLIENT_ID`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`).
3. Ensure your Terraform uses a **Remote Backend** (e.g., `azurerm` Blob Storage) so the pipeline reads the shared production state.
4. *(Optional)* Add a Microsoft Teams or Slack webhook call inside the `EXIT_CODE -eq 2` block for instant alerts.
