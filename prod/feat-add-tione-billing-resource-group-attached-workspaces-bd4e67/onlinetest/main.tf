provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_tione_billing_resource_group_attached_workspaces
# data source (DescribeBillingResourceGroupAttachedWorkspaces, tione v20211111).
#
# Schema authority (assess conclusion / provider schema):
#   Required inputs : resource_group_id (string)
#   Optional inputs : ti_project_id (string)
#   Computed output : id (string, random token from fwHelper.BuildToken())
#
# DescribeBillingResourceGroupAttachedWorkspaces is a pure read query: it
# creates/destroys nothing on the cloud, so `terraform test` leaves no
# residue. The dependency billing resource group is injected via
# `resource_group_id` (dependency form); this provider build exposes no
# billing-resource-group resource, so it cannot be self-created. The guard
# resource below only enforces that the dependency id is filled before
# plan/apply (terraform_data is a built-in local resource, zero cost, fully
# destroyable).
#
# Note: the API response currently exposes no business field (only RequestId,
# consistent across IACP metadata, the vendored SDK and the official docs),
# so the data source state carries the query inputs plus the random token id;
# the asserts therefore verify the read identity and the preserved query
# inputs against the real cloud response.

resource "terraform_data" "dependency_guard" {
  input = var.resource_group_id

  lifecycle {
    precondition {
      condition     = var.resource_group_id != ""
      error_message = "resource_group_id must be filled in the dependency form: DescribeBillingResourceGroupAttachedWorkspaces requires an existing TI-ONE billing resource group id (rsg-xxxxxxxx)."
    }
  }
}

# Query the workspaces attached to a TI-ONE billing resource group.
data "tencentcloud_tione_billing_resource_group_attached_workspaces" "this" {
  resource_group_id = var.resource_group_id
  ti_project_id     = var.ti_project_id
}

output "attached_workspaces_data_source_id" {
  value = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id
}

output "attached_workspaces_resource_group_id" {
  value = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id
}
