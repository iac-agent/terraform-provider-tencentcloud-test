# Online test for tencentcloud_databuddy_workflow
# (CreateWorkflow / GetWorkflow / UpdateWorkflow / DeleteWorkflow,
# databuddy v20260715).
#
# `terraform test` runs against the real cloud: no mock override here, every
# assert checks values returned by the cloud. The workflow is created by this
# run only and destroyed at the end of the test (no residue).

# Create: Required arguments (workspace_id, base_info.workflow_name) plus the
# in-place-updatable fields base_info.description and advance_config.
run "apply_create_workflow" {
  command = apply

  # --- identity: the cloud-returned WorkflowId is part of the composite id ---
  assert {
    condition = (
      tencentcloud_databuddy_workflow.example.id != null &&
      tencentcloud_databuddy_workflow.example.id != "" &&
      length(split("#", tencentcloud_databuddy_workflow.example.id)) == 2 &&
      split("#", tencentcloud_databuddy_workflow.example.id)[0] == var.workspace_id &&
      split("#", tencentcloud_databuddy_workflow.example.id)[1] != ""
    )
    error_message = "id should be the composite workspace_id#workflow_id with a non-empty cloud workflow id, got: ${tencentcloud_databuddy_workflow.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.workspace_id == var.workspace_id
    error_message = "workspace_id should stay consistent with the configuration, got: ${tencentcloud_databuddy_workflow.example.workspace_id}"
  }

  # --- required / changed fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_workflow.example.base_info.workflow_name == local.workflow_name
    error_message = "base_info.workflow_name should be ${local.workflow_name}, got: ${tencentcloud_databuddy_workflow.example.base_info.workflow_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.base_info.description == var.description
    error_message = "base_info.description should be ${var.description}, got: ${tencentcloud_databuddy_workflow.example.base_info.description}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.advance_config.queuing_mode == "ON"
    error_message = "advance_config.queuing_mode should stay ON as configured, got: ${tencentcloud_databuddy_workflow.example.advance_config.queuing_mode}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.advance_config.max_concurrent_num == 1
    error_message = "advance_config.max_concurrent_num should stay 1 as configured, got: ${tencentcloud_databuddy_workflow.example.advance_config.max_concurrent_num}"
  }
}

# Second run shares the state of the first one: only base_info.description
# changes (Optional, non-ForceNew, covered by UpdateWorkflow), triggering an
# in-place update instead of a destroy/recreate.
run "apply_update_workflow" {
  command = apply

  variables {
    description = "tf-agentflow online test workflow (updated)"
  }

  assert {
    condition = (
      tencentcloud_databuddy_workflow.example.id != null &&
      tencentcloud_databuddy_workflow.example.id != "" &&
      length(split("#", tencentcloud_databuddy_workflow.example.id)) == 2
    )
    error_message = "workflow id should stay a non-empty composite workspace_id#workflow_id after update, got: ${tencentcloud_databuddy_workflow.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.base_info.workflow_name == local.workflow_name
    error_message = "base_info.workflow_name must stay ${local.workflow_name} after the update, got: ${tencentcloud_databuddy_workflow.example.base_info.workflow_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.base_info.description == "tf-agentflow online test workflow (updated)"
    error_message = "base_info.description should read back the updated value, got: ${tencentcloud_databuddy_workflow.example.base_info.description}"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.example.workspace_id == var.workspace_id
    error_message = "workspace_id must stay ${var.workspace_id} after the update, got: ${tencentcloud_databuddy_workflow.example.workspace_id}"
  }

  assert {
    condition = (
      tencentcloud_databuddy_workflow.example.advance_config.queuing_mode == "ON" &&
      tencentcloud_databuddy_workflow.example.advance_config.max_concurrent_num == 1
    )
    error_message = "advance_config must survive the update unchanged, got: ${jsonencode(tencentcloud_databuddy_workflow.example.advance_config)}"
  }
}
