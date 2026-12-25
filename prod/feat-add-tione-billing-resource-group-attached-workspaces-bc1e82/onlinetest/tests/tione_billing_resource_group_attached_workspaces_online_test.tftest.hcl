# Online tests for the tencentcloud_tione_billing_resource_group_attached_workspaces
# data source (DescribeBillingResourceGroupAttachedWorkspaces, tione v20211111).
#
# No override_data / mock values are used: every run block applies the data
# block against the real cloud API and asserts the actual read result. The
# query is read-only and creates nothing on the cloud; the only managed object
# (terraform_data.dependency_guard) is a local, zero-cost, fully destroyable
# guard.
#
# Dependency id is injected as the variable resource_group_id from the
# "01 执行前置" dependency form (TF_VAR_resource_group_id).

# Case 1 - basic query: only the required resource_group_id, default workspace
# (ti_project_id unset).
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

  # --- the computed workspaces list is materialized (possibly empty), never an error ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces != null
    error_message = "computed workspaces list should be materialized by the read (an empty result is a legitimately empty list, not an error)"
  }

  assert {
    condition     = length(data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces) >= 0
    error_message = "computed workspaces list should expose a readable length"
  }

  # --- every returned workspace element exposes its nested structure ---
  assert {
    condition = alltrue([
      for w in data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces :
      can(w.ti_project_id) && can(w.ti_project_name) && can(w.running_jobs)
    ])
    error_message = "each workspaces element should expose ti_project_id / ti_project_name / running_jobs as declared by the schema"
  }
}

# Case 2 - conditional query: resource_group_id + explicit ti_project_id
# ("0" = default workspace, per the provider doc example).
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

  # --- the computed workspaces list and its nested running_jobs are readable ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces != null
    error_message = "computed workspaces list should be materialized for the explicit-workspace query"
  }

  assert {
    condition = alltrue([
      for w in data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces :
      can(w.ti_project_id) && can(w.running_jobs) && (w.running_jobs == null ? true : alltrue([
        for j in w.running_jobs :
        can(j.task_id) && can(j.task_name) && can(j.task_status) && can(j.task_resource_infos) && can(j.instance_set) && can(j.pod_names)
      ]))
    ])
    error_message = "each running_jobs element should expose task_id / task_name / task_status / task_resource_infos / instance_set / pod_names as declared by the schema"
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

  # --- the token is regenerated per read (state id carries no cloud meaning) ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.id != run.query_attached_workspaces_with_project.attached_workspaces_data_source_id
    error_message = "repeated read should generate a new random token id each time instead of reusing the previous one"
  }

  # --- repeated read keeps the query inputs exactly as configured ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.resource_group_id == var.resource_group_id && data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.ti_project_id == "0"
    error_message = "repeated read should keep resource_group_id / ti_project_id exactly as configured"
  }

  # --- the computed workspaces list stays readable on a repeated read ---
  assert {
    condition     = data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces != null && length(data.tencentcloud_tione_billing_resource_group_attached_workspaces.this.workspaces) == run.query_attached_workspaces_with_project.attached_workspaces_count
    error_message = "repeated read of the same filter should return the same number of attached workspaces"
  }
}
