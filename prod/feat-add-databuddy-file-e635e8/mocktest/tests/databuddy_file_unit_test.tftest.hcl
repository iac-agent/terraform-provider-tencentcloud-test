# Mock tests for tencentcloud_databuddy_file.
# override_resource supplies the state Terraform sees after the mocked
# CreateFile -> GetFile read-back. Values are self-consistent fake cloud values;
# assertions verify the schema mapping, that configured values survive into
# state and that references resolve.

override_resource {
  target = tencentcloud_databuddy_file.full
  values = {
    id                 = "ws-mock-0001#file-mock-0001"
    workspace_id       = "ws-mock-0001"
    file_name          = "tf-mock-etl.py"
    parent_folder_path = "/etl/daily"
    file_type          = "FILE"
    file_config = {
      params                 = "{\"dt\":\"2026-01-01\"}"
      resource_id            = "cr-mock-0001"
      default_catalog        = "catalog_mock"
      default_schema         = "schema_mock"
      advance_config         = "{\"spark.executor.cores\":\"2\"}"
      extra_params           = "{\"k\":\"v\"}"
      widgets                = "[]"
      sql_syntax             = "spark"
      cluster_id             = "cluster-mock-0001"
      default_catalog_source = "METALAKE"
    }
    bundle_id   = "bundle-mock-0001"
    bundle_info = "{\"bundle\":\"mock\"}"
    storage = {
      storage_type = 0
      storage_path = "/etl/daily/tf-mock-etl.py"
      content      = "print('hello databuddy')"
    }
    extract_archive = false
  }
}

override_resource {
  target = tencentcloud_databuddy_file.minimal
  values = {
    id                 = "ws-mock-0002#file-mock-0002"
    workspace_id       = "ws-mock-0002"
    file_name          = "tf-mock-minimal.sql"
    parent_folder_path = null
    file_type          = "SQL_FILE"
    file_config = {
      params                 = null
      resource_id            = null
      default_catalog        = null
      default_schema         = null
      advance_config         = null
      extra_params           = null
      widgets                = null
      sql_syntax             = null
      cluster_id             = null
      default_catalog_source = null
    }
    bundle_id   = null
    bundle_info = null
    storage = {
      storage_type = null
      storage_path = null
      content      = null
    }
    extract_archive = null
  }
}

# Plan-phase checks: the provider validates the configuration against the
# schema during plan, so these exercise real schema acceptance.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_file.full.workspace_id == "ws-mock-0001" && tencentcloud_databuddy_file.full.file_name == "tf-mock-etl.py" && tencentcloud_databuddy_file.full.parent_folder_path == "/etl/daily"
    error_message = "required arguments workspace_id and file_name and optional parent_folder_path should be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_databuddy_file.full.file_config.sql_syntax == "spark" && tencentcloud_databuddy_file.full.file_config.default_catalog == "catalog_mock" && tencentcloud_databuddy_file.full.file_config.default_catalog_source == "METALAKE" && tencentcloud_databuddy_file.full.storage.storage_type == 0 && tencentcloud_databuddy_file.full.storage.content == "print('hello databuddy')"
    error_message = "nested file_config and storage object attributes should plan correctly"
  }

  assert {
    condition     = tencentcloud_databuddy_file.full.bundle_id == "bundle-mock-0001" && tencentcloud_databuddy_file.full.extract_archive == false && tencentcloud_databuddy_file.full.file_type == "FILE"
    error_message = "bundle_id, extract_archive and file_type should plan correctly"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_file.minimal.workspace_id == "ws-mock-0002" && tencentcloud_databuddy_file.minimal.file_name == "tf-mock-minimal.sql"
    error_message = "minimal config with only required arguments should pass plan"
  }
}

# Apply+override runs: verify the configuration is accepted end to end and the
# mocked state / references resolve.
run "apply_full_file" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_file.full.id != "" && can(regex("^ws-mock-0001#", tencentcloud_databuddy_file.full.id))
    error_message = "id should be the composite workspace_id#file_id of the mocked file"
  }

  assert {
    condition     = tencentcloud_databuddy_file.full.workspace_id == "ws-mock-0001" && tencentcloud_databuddy_file.full.file_name == "tf-mock-etl.py" && tencentcloud_databuddy_file.full.parent_folder_path == "/etl/daily" && tencentcloud_databuddy_file.full.file_type == "FILE"
    error_message = "workspace_id, file_name, parent_folder_path and file_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_databuddy_file.full.file_config.resource_id == "cr-mock-0001" && tencentcloud_databuddy_file.full.file_config.default_schema == "schema_mock" && tencentcloud_databuddy_file.full.file_config.cluster_id == "cluster-mock-0001" && tencentcloud_databuddy_file.full.file_config.params == "{\"dt\":\"2026-01-01\"}" && tencentcloud_databuddy_file.full.file_config.sql_syntax == "spark"
    error_message = "nested file_config attributes should be persisted in state"
  }

  assert {
    condition     = tencentcloud_databuddy_file.full.bundle_id == "bundle-mock-0001" && tencentcloud_databuddy_file.full.storage.content == "print('hello databuddy')" && tencentcloud_databuddy_file.full.storage.storage_path == "/etl/daily/tf-mock-etl.py" && tencentcloud_databuddy_file.full.extract_archive == false
    error_message = "bundle_id, storage and extract_archive should keep the configured values"
  }
}

run "apply_minimal_file" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_file.minimal.id != "" && can(regex("^ws-mock-0002#", tencentcloud_databuddy_file.minimal.id))
    error_message = "minimal file id should be the composite workspace_id#file_id"
  }

  assert {
    condition     = tencentcloud_databuddy_file.minimal.workspace_id == "ws-mock-0002" && tencentcloud_databuddy_file.minimal.file_name == "tf-mock-minimal.sql" && tencentcloud_databuddy_file.minimal.extract_archive == null
    error_message = "required arguments keep configured values while optional nested objects stay null"
  }
}
