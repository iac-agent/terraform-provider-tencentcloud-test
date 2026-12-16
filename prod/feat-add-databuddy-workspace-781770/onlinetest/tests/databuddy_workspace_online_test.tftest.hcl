# Online test for tencentcloud_databuddy_workspace
# (CreateWorkspace / GetWorkspace / UpdateWorkspace / DeleteWorkspace,
# databuddy v20260715).
#
# `terraform test` runs against the real cloud: no mock override here, every
# assert checks values returned by the cloud. The workspace is created by this
# run only and destroyed at the end of the test (no residue).

run "apply_create_workspace" {
  command = apply

  # --- identity: the cloud-returned WorkspaceId becomes the resource id ---
  assert {
    condition     = tencentcloud_databuddy_workspace.example.id != null && tencentcloud_databuddy_workspace.example.id != ""
    error_message = "workspace id should be a non-empty cloud id, got: ${tencentcloud_databuddy_workspace.example.id}"
  }

  # --- required fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_workspace.example.workspace_name == local.name
    error_message = "workspace_name should be ${local.name}, got: ${tencentcloud_databuddy_workspace.example.workspace_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_workspace.example.workspace_region == var.region
    error_message = "workspace_region should be ${var.region}, got: ${tencentcloud_databuddy_workspace.example.workspace_region}"
  }

  # --- optional changed field read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_workspace.example.description == var.description
    error_message = "description should be ${var.description}, got: ${tencentcloud_databuddy_workspace.example.description}"
  }
}

# Second run shares the state of the first one: only the description changes
# (an Optional, non-ForceNew, update-covered attribute), which triggers
# UpdateWorkspace in place instead of a destroy/recreate.
run "apply_update_workspace" {
  command = apply

  variables {
    description = "tf-agentflow online test workspace (updated)"
  }

  assert {
    condition     = tencentcloud_databuddy_workspace.example.id != null && tencentcloud_databuddy_workspace.example.id != ""
    error_message = "workspace id should stay non-empty after update, got: ${tencentcloud_databuddy_workspace.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_workspace.example.workspace_name == local.name
    error_message = "workspace_name must stay ${local.name} after the update, got: ${tencentcloud_databuddy_workspace.example.workspace_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_workspace.example.description == "tf-agentflow online test workspace (updated)"
    error_message = "description should read back the updated value, got: ${tencentcloud_databuddy_workspace.example.description}"
  }
}
