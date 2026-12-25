# Mock tests for the
# tencentcloud_tione_billing_resource_group_attached_workspaces data source
# (DescribeBillingResourceGroupAttachedWorkspaces, tione v20211111).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * `resource_group_id` is Required (string, ResourceGroupId);
#   * `ti_project_id` is Optional (string, TiProjectId);
#   * `id` is a Computed random token (JSON resource_id = fwHelper.BuildToken());
#   * `workspaces` is a Computed ListNestedAttribute, each element having
#     `ti_project_id`, `ti_project_name` and `running_jobs` (task_id,
#     task_name, task_type, task_status, sub_uin, sub_uin_name, start_time,
#     task_resource_infos[], instance_set[], pod_names[]).
#
# Mock mode never executes the provider Read (override_data replaces the whole
# data source result); the value of these runs is the schema validation
# Terraform performs on plan, plus reference/output resolution on apply.
#
# Terraform cannot build a "list of object" value for a framework
# ListNestedAttribute inside override_data (tuple vs object type error), so
# `workspaces` is not mocked; Terraform synthesizes an empty list and the
# per-element mapping is covered by the provider's Go unit tests
# (tencentcloud/services/tione/data_source_tc_tione_billing_resource_group_attached_workspaces_test.go).

override_data {
  target = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal
  values = {
    id = "mock-tione-attached-ws-token-minimal-bc1e82"
  }
}

override_data {
  target = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full
  values = {
    id = "mock-tione-attached-ws-token-full-bc1e82"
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

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.workspaces == null || length(data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.workspaces) == 0
    error_message = "computed workspaces attribute should plan as an empty/null list for the minimal configuration"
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
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.id == "mock-tione-attached-ws-token-minimal-bc1e82" && output.minimal_attached_workspaces_id == "mock-tione-attached-ws-token-minimal-bc1e82"
    error_message = "minimal data source id should be exposed and resolvable via output"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.minimal.resource_group_id == "rg-mock-group-0001"
    error_message = "minimal data source should retain the configured resource_group_id in state"
  }
}

# Apply + override: full configuration is accepted and references/outputs
# resolve through the id and nested workspaces attributes.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.id == "mock-tione-attached-ws-token-full-bc1e82" && output.full_attached_workspaces_id == "mock-tione-attached-ws-token-full-bc1e82"
    error_message = "full data source id should be exposed and resolvable via output"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.resource_group_id == "rg-mock-group-0002" && data.tencentcloud_tione_billing_resource_group_attached_workspaces.full.ti_project_id == "ti-mock-project-0001"
    error_message = "full data source should retain resource_group_id / ti_project_id in state"
  }

  assert {
    condition     = output.full_attached_workspaces == null || length(output.full_attached_workspaces) == 0
    error_message = "unmocked computed workspaces attribute should resolve to an empty/null list without error"
  }
}
