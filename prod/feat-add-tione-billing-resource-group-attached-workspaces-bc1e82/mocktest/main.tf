provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the workspaces attached to a TI-ONE billing resource group
# (DescribeBillingResourceGroupAttachedWorkspaces, tione v20211111).
# Only `resource_group_id` is Required; `ti_project_id` is Optional.

data "tencentcloud_tione_billing_resource_group_attached_workspaces" "minimal" {
  resource_group_id = "rg-mock-group-0001"
}

data "tencentcloud_tione_billing_resource_group_attached_workspaces" "full" {
  resource_group_id = "rg-mock-group-0002"
  ti_project_id     = "ti-mock-project-0001"
}

output "minimal_attached_workspaces_id" {
  value = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.id
}

output "full_attached_workspaces_id" {
  value = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.id
}

output "full_attached_workspaces" {
  value = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.workspaces
}
