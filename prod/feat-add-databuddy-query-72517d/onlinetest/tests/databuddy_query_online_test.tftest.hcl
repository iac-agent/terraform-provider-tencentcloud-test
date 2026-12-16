# Online test for tencentcloud_databuddy_query
# (CreateQuery / GetQuery / UpdateQuery / DeleteQuery, databuddy v20260715).
#
# `terraform test` runs against the real cloud: no override_resource / mock
# values are used, every assert checks values returned by the cloud. The SQL
# script is created by this run only and destroyed at the end of the test
# (DeleteQuery), leaving no residue in the workspace.

run "apply_create_query" {
  command = apply

  # --- identity: the cloud-returned QueryId becomes part of the composite id ---
  assert {
    condition     = tencentcloud_databuddy_query.example.id != null && tencentcloud_databuddy_query.example.id != ""
    error_message = "query id should be a non-empty cloud id, got: ${tencentcloud_databuddy_query.example.id}"
  }

  assert {
    condition     = can(regex("^${var.workspace_id}#.+$", tencentcloud_databuddy_query.example.id))
    error_message = "id should be the composite workspace_id#query_id built by the provider, got: ${tencentcloud_databuddy_query.example.id}"
  }

  # --- required fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_query.example.workspace_id == var.workspace_id
    error_message = "workspace_id should stay consistent with the configuration, got: ${tencentcloud_databuddy_query.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_query.example.query_name == local.query_name
    error_message = "query_name should be ${local.query_name}, got: ${tencentcloud_databuddy_query.example.query_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_query.example.parent_folder_id == var.parent_folder_id
    error_message = "parent_folder_id should be ${var.parent_folder_id}, got: ${tencentcloud_databuddy_query.example.parent_folder_id}"
  }

  # --- query_config / storage written right after create through UpdateQuery ---
  assert {
    condition     = tencentcloud_databuddy_query.example.query_config.sql_syntax == var.sql_syntax
    error_message = "query_config.sql_syntax should be ${var.sql_syntax}, got: ${tencentcloud_databuddy_query.example.query_config.sql_syntax}"
  }

  assert {
    condition     = tencentcloud_databuddy_query.example.storage.content == base64encode(var.sql_content)
    error_message = "storage.content should read back the base64 encoded SQL content configured, got: ${tencentcloud_databuddy_query.example.storage.content}"
  }

  assert {
    condition     = tencentcloud_databuddy_query.example.storage.storage_type == 1
    error_message = "storage.storage_type should stay 1 as configured, got: ${tencentcloud_databuddy_query.example.storage.storage_type}"
  }
}

# Second run shares the state of the first one: only storage.content changes
# (an Optional, non-ForceNew attribute covered by UpdateQuery), so this
# exercises the in-place Update path instead of a destroy/recreate.
run "apply_update_query" {
  command = apply

  variables {
    sql_content = var.sql_content_updated
  }

  # --- in-place update: the composite id is carried over from the first run ---
  assert {
    condition     = tencentcloud_databuddy_query.example.id == run.apply_create_query.id
    error_message = "updating storage.content must be in-place, so the id should stay ${run.apply_create_query.id}, got: ${tencentcloud_databuddy_query.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_query.example.query_name == local.query_name
    error_message = "query_name must stay ${local.query_name} after the update, got: ${tencentcloud_databuddy_query.example.query_name}"
  }

  assert {
    condition     = tencentcloud_databuddy_query.example.workspace_id == var.workspace_id
    error_message = "workspace_id must stay ${var.workspace_id} after the update, got: ${tencentcloud_databuddy_query.example.workspace_id}"
  }

  # --- updated field reads back the new value ---
  assert {
    condition     = tencentcloud_databuddy_query.example.storage.content == base64encode(var.sql_content_updated)
    error_message = "storage.content should read back the updated SQL content, got: ${tencentcloud_databuddy_query.example.storage.content}"
  }

  # --- untouched field survives the update ---
  assert {
    condition     = tencentcloud_databuddy_query.example.query_config.sql_syntax == var.sql_syntax
    error_message = "query_config.sql_syntax must stay ${var.sql_syntax} after the update, got: ${tencentcloud_databuddy_query.example.query_config.sql_syntax}"
  }
}
