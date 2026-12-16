# Online test for tencentcloud_databuddy_file
# (CreateFile / GetFile / GetFileContent / UpdateFile / DeleteFile,
# databuddy v20260715).
#
# `terraform test` runs against the real cloud: no mock override here, every
# assert checks values returned by the cloud. The file is created by this run
# only and destroyed at the end of the test (no residue).

run "apply_create_file" {
  command = apply

  # --- identity: the cloud-returned FileId becomes part of the composite id ---
  assert {
    condition     = tencentcloud_databuddy_file.example.id != null && tencentcloud_databuddy_file.example.id != ""
    error_message = "file id should be a non-empty cloud id, got: ${tencentcloud_databuddy_file.example.id}"
  }

  assert {
    condition     = split("#", tencentcloud_databuddy_file.example.id)[0] == var.workspace_id
    error_message = "id should be the composite workspace_id#file_id, got: ${tencentcloud_databuddy_file.example.id}"
  }

  # --- required fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_file.example.workspace_id == var.workspace_id
    error_message = "workspace_id should stay consistent with the configuration, got: ${tencentcloud_databuddy_file.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.file_name == local.file_name
    error_message = "file_name should be ${local.file_name}, got: ${tencentcloud_databuddy_file.example.file_name}"
  }

  # --- optional fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_file.example.parent_folder_path == var.parent_folder_path
    error_message = "parent_folder_path should be ${var.parent_folder_path}, got: ${tencentcloud_databuddy_file.example.parent_folder_path}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.file_type == var.file_type
    error_message = "file_type should be ${var.file_type}, got: ${tencentcloud_databuddy_file.example.file_type}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.storage.content == var.file_content
    error_message = "storage.content should read back the configured content, got: ${tencentcloud_databuddy_file.example.storage.content}"
  }
}

# Second run shares the state of the first one: only the file content changes
# (Optional, non-ForceNew, UpdateFile-covered storage -> UPDATE_CONTENT), which
# triggers an in-place update instead of a destroy/recreate.
run "apply_update_file_content" {
  command = apply

  variables {
    file_content = "print('hello databuddy tfagentflow updated')\n"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.id != null && tencentcloud_databuddy_file.example.id != ""
    error_message = "file id should stay non-empty after update, got: ${tencentcloud_databuddy_file.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.workspace_id == var.workspace_id
    error_message = "workspace_id must stay ${var.workspace_id} after the update, got: ${tencentcloud_databuddy_file.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.file_name == local.file_name
    error_message = "file_name must stay ${local.file_name} after the update, got: ${tencentcloud_databuddy_file.example.file_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.file_type == var.file_type
    error_message = "file_type must stay ${var.file_type} after the update, got: ${tencentcloud_databuddy_file.example.file_type}"
  }

  assert {
    condition     = tencentcloud_databuddy_file.example.storage.content == var.file_content
    error_message = "storage.content should read back the updated value, got: ${tencentcloud_databuddy_file.example.storage.content}"
  }
}
