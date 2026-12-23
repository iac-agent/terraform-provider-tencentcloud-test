# Mock tests for the
# tencentcloud_tione_billing_resource_group_attached_workspaces data source
# (DescribeBillingResourceGroupAttachedWorkspaces, tione v20211111).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * `resource_group_id` is Required (string, ResourceGroupId);
#   * `ti_project_id` is Optional (string, TiProjectId);
#   * `id` is a Computed random token (JSON resource_id = fwHelper.BuildToken());
#   * the IACP metadata response tree only registers RequestId, so the data
#     source exposes no business output attribute besides the state id.
#
# Mock mode never executes the provider Read (override_data replaces the whole
# data source result); the value of these runs is the schema validation
# Terraform performs on plan, plus reference/output resolution on apply.

override_data {
  target = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal
  values = {
    id = "mock-tione-arg-attached-ws-token-minimal-bd4e67"
  }
}

override_data {
  target = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full
  values = {
    id = "mock-tione-arg-attached-ws-token-full-bd4e67"
  }
}

# Schema check: only `resource_group_id` is Required, so a block with just
# that argument must pass plan; the omitted Optional `ti_project_id` stays
# null (not defaulted by the schema).
run "plan_minimal" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.resource_group_id == "rg-mock-group-0001"
    error_message = "required argument resource_group_id should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.ti_project_id == null
    error_message = "omitted Optional ti_project_id must stay null instead of being defaulted by the schema"
  }
}

# Schema check: the full query configuration (Required + Optional arguments)
# must be accepted at plan.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.resource_group_id == "rg-mock-group-0002" && data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.ti_project_id == "ti-mock-project-0001"
    error_message = "resource_group_id / ti_project_id should plan correctly"
  }
}

# Apply + override: minimal configuration (only Required
# `resource_group_id`) is accepted end to end and the mocked id resolves.
run "apply_minimal" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.id == "mock-tione-arg-attached-ws-token-minimal-bd4e67" && output.minimal_attached_workspaces_id == "mock-tione-arg-attached-ws-token-minimal-bd4e67"
    error_message = "minimal data source id should be exposed and resolvable via output"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.resource_group_id == "rg-mock-group-0001"
    error_message = "minimal data source should retain the configured resource_group_id in state"
  }
}

# Apply + override: full configuration is accepted and references/outputs
# resolve through the id attribute.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.id == "mock-tione-arg-attached-ws-token-full-bd4e67" && output.full_attached_workspaces_id == "mock-tione-arg-attached-ws-token-full-bd4e67"
    error_message = "full data source id should be exposed and resolvable via output"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.resource_group_id == "rg-mock-group-0002" && data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.ti_project_id == "ti-mock-project-0001"
    error_message = "full data source should retain resource_group_id / ti_project_id in state"
  }
}
