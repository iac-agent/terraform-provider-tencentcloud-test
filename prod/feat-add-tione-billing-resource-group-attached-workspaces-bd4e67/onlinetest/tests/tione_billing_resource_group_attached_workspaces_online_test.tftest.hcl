# Online tests for the tencentcloud_tione_billing_resource_group_attached_workspaces
# data source (DescribeBillingResourceGroupAttachedWorkspaces, tione v20211111).
#
# No override_data / mock values are used: the run blocks apply the data block
# against the real cloud API and assert the actual read result. The query is
# read-only and creates nothing on the cloud; the only managed object
# (terraform_data.dependency_guard) is a local, zero-cost, fully destroyable
# guard.
#
# Dependency id is injected as the variable resource_group_id from the
# "01 执行前置" dependency form (TF_VAR_resource_group_id).

# Case 1 - basic query: only the required resource_group_id, default
# workspace (ti_project_id unset).
run "query_attached_workspaces_by_group" {
  command = apply

  variables {
    ti_project_id = null
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != null && data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id}"
  }

  # --- required query input is preserved in state exactly as configured ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id == var.resource_group_id
    error_message = "resource_group_id should be preserved in state exactly as configured, got: ${data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id}"
  }

  # --- optional ti_project_id stays null when not set ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.ti_project_id == null
    error_message = "ti_project_id should stay null in state when it is not configured (default workspace query)"
  }
}

# Case 2 - conditional query: resource_group_id + explicit ti_project_id
# (0 = default workspace, per the provider doc example).
run "query_attached_workspaces_with_project" {
  command = apply

  variables {
    ti_project_id = "0"
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != null && data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id}"
  }

  # --- query inputs are preserved in state exactly as configured ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id == var.resource_group_id
    error_message = "resource_group_id should be preserved in state exactly as configured, got: ${data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.ti_project_id == "0"
    error_message = "ti_project_id should keep the configured value 0, got: ${data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.ti_project_id}"
  }
}

# Case 3 - repeat/stability: re-apply the same conditional query and confirm
# the read stays well-formed (fresh non-empty token id, inputs unchanged).
run "query_attached_workspaces_repeat" {
  command = apply

  variables {
    ti_project_id = "0"
  }

  # --- repeated read still yields a fresh non-empty token id ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != null && data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != ""
    error_message = "repeated read should still return a non-empty random token id, got: ${data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id}"
  }

  # --- repeated read keeps the query inputs exactly as configured ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id == var.resource_group_id && data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.ti_project_id == "0"
    error_message = "repeated read should keep resource_group_id / ti_project_id exactly as configured"
  }
}
