# Online test for tencentcloud_databuddy_catalog
# (CreateCatalog / GetCatalog / UpdateCatalog / DeleteCatalog,
# databuddy v20260715).
#
# `terraform test` runs against the real cloud: no mock override here, every
# assert checks values returned by the cloud. The catalog is created by this
# run only and destroyed at the end of the test (no residue).

run "apply_create_catalog" {
  command = apply

  # --- identity: the cloud-returned CatalogId becomes the resource id ---
  assert {
    condition     = tencentcloud_databuddy_catalog.example.id != null && tencentcloud_databuddy_catalog.example.id != ""
    error_message = "catalog id should be a non-empty cloud id, got: ${tencentcloud_databuddy_catalog.example.id}"
  }

  # --- required fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_catalog.example.workspace_id == var.workspace_id
    error_message = "workspace_id should stay consistent with the configuration, got: ${tencentcloud_databuddy_catalog.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.example.name == local.name
    error_message = "name should be ${local.name}, got: ${tencentcloud_databuddy_catalog.example.name}"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.example.type == var.catalog_type
    error_message = "type should be ${var.catalog_type}, got: ${tencentcloud_databuddy_catalog.example.type}"
  }

  # --- optional, update-covered field read back consistent with the config ---
  assert {
    condition     = tencentcloud_databuddy_catalog.example.comment == var.comment
    error_message = "comment should be ${var.comment}, got: ${tencentcloud_databuddy_catalog.example.comment}"
  }
}

# Second run shares the state of the first one: only `comment` changes (an
# Optional, non-ForceNew, UpdateCatalog-covered attribute), which triggers an
# in-place update instead of a destroy/recreate.
run "apply_update_catalog_comment" {
  command = apply

  variables {
    comment = "tf-agentflow online test catalog (updated)"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.example.id != null && tencentcloud_databuddy_catalog.example.id != ""
    error_message = "catalog id should stay non-empty after update, got: ${tencentcloud_databuddy_catalog.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.example.name == local.name
    error_message = "name must stay ${local.name} after the update, got: ${tencentcloud_databuddy_catalog.example.name}"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.example.type == var.catalog_type
    error_message = "type must stay ${var.catalog_type} after the update, got: ${tencentcloud_databuddy_catalog.example.type}"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.example.comment == "tf-agentflow online test catalog (updated)"
    error_message = "comment should read back the updated value, got: ${tencentcloud_databuddy_catalog.example.comment}"
  }
}
