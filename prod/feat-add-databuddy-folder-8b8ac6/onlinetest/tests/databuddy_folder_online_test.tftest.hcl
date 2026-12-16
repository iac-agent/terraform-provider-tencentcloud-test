# Online test for tencentcloud_databuddy_folder
# (CreateFolder / GetFolder / UpdateFolder / DeleteFolder, databuddy v20260715).
#
# `terraform test` runs against the real cloud: no mock override here, every
# assert checks values returned by the cloud. The folder is created by this
# run only and destroyed at the end of the test (no residue).

run "apply_create_folder" {
  command = apply

  # --- identity: the cloud-returned FolderId becomes the resource id ---
  assert {
    condition     = tencentcloud_databuddy_folder.example.id != null && tencentcloud_databuddy_folder.example.id != ""
    error_message = "folder id should be a non-empty cloud id, got: ${tencentcloud_databuddy_folder.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.folder_id != null && tencentcloud_databuddy_folder.example.folder_id != ""
    error_message = "folder_id should be a non-empty cloud id, got: ${tencentcloud_databuddy_folder.example.folder_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.id == "${var.workspace_id}#${tencentcloud_databuddy_folder.example.folder_id}"
    error_message = "id should be the composite workspace_id#folder_id, got: ${tencentcloud_databuddy_folder.example.id}"
  }

  # --- required fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_folder.example.workspace_id == var.workspace_id
    error_message = "workspace_id should stay consistent with the configuration, got: ${tencentcloud_databuddy_folder.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.folder_name == local.name
    error_message = "folder_name should be ${local.name}, got: ${tencentcloud_databuddy_folder.example.folder_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.folder_type == "FOLDER"
    error_message = "folder_type should stay FOLDER as configured, got: ${tencentcloud_databuddy_folder.example.folder_type}"
  }
}

# Second run shares the state of the first one: only folder_name changes
# (an Optional, non-ForceNew, update-covered attribute), which triggers
# UpdateFolder (OperationType=1 rename) instead of a destroy/recreate.
run "apply_update_folder" {
  command = apply

  variables {
    folder_name = var.folder_name_updated
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.id != null && tencentcloud_databuddy_folder.example.id != ""
    error_message = "folder id should stay non-empty after update, got: ${tencentcloud_databuddy_folder.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.folder_id != null && tencentcloud_databuddy_folder.example.folder_id != ""
    error_message = "folder_id should stay non-empty after update, got: ${tencentcloud_databuddy_folder.example.folder_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.folder_name == local.name_updated
    error_message = "folder_name should read back the updated value ${local.name_updated}, got: ${tencentcloud_databuddy_folder.example.folder_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.workspace_id == var.workspace_id
    error_message = "workspace_id must survive the update unchanged, got: ${tencentcloud_databuddy_folder.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.example.folder_type == "FOLDER"
    error_message = "folder_type must survive the update unchanged, got: ${tencentcloud_databuddy_folder.example.folder_type}"
  }
}
