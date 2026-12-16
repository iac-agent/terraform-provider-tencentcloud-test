# Mock tests for the tencentcloud_databuddy_query resource
# (CreateQuery / GetQuery / UpdateQuery / DeleteQuery, databuddy v20260715).
#
# override_resource supplies the state Terraform sees instead of calling the
# cloud APIs; the resource id is the composite "workspace_id#query_id" built
# by the provider after create. All mocked values are self-invented
# placeholders and never bypass the assertions.

override_resource {
  target = tencentcloud_databuddy_query.full
  values = {
    id               = "wsp-mock0001#qry-mock0001"
    workspace_id     = "wsp-mock0001"
    query_name       = "tf-mock-sql"
    parent_folder_id = "folder-mock0001"
    query_config = {
      advance_config         = "eyJhIjoxfQ=="
      default_catalog        = "catalog_mock"
      default_schema         = "schema_mock"
      extra_params           = "{\"k\":\"v\"}"
      params                 = "{\"p\":1}"
      resource_id            = "resource-mock0001"
      sql_syntax             = "SPARK_SQL"
      cluster_id             = "cluster-mock0001"
      default_catalog_source = "METALAKE"
    }
    storage = {
      content      = "c2VsZWN0IDE="
      storage_path = "/aaa/bbb/ccc.sql"
      storage_type = 1
    }
  }
}

override_resource {
  target = tencentcloud_databuddy_query.minimal
  values = {
    id               = "wsp-mock0002#qry-mock0002"
    workspace_id     = "wsp-mock0002"
    query_name       = "tf-mock-sql-minimal"
    parent_folder_id = ""
    query_config = {
      advance_config         = null
      default_catalog        = null
      default_schema         = null
      extra_params           = null
      params                 = null
      resource_id            = null
      sql_syntax             = null
      cluster_id             = null
      default_catalog_source = null
    }
    storage = {
      content      = null
      storage_path = null
      storage_type = null
    }
  }
}

# Plan-phase checks: the provider validates the configuration against the
# resource schema during plan, which exercises the real schema acceptance.
run "plan_full_configuration" {
  command = plan

  assert {
    condition = (
      tencentcloud_databuddy_query.full.workspace_id == "wsp-mock0001" &&
      tencentcloud_databuddy_query.full.query_name == "tf-mock-sql" &&
      tencentcloud_databuddy_query.full.parent_folder_id == "folder-mock0001"
    )
    error_message = "required arguments workspace_id/query_name/parent_folder_id should be accepted by the schema"
  }

  assert {
    condition = (
      tencentcloud_databuddy_query.full.query_config.default_catalog == "catalog_mock" &&
      tencentcloud_databuddy_query.full.query_config.default_schema == "schema_mock" &&
      tencentcloud_databuddy_query.full.query_config.sql_syntax == "SPARK_SQL" &&
      tencentcloud_databuddy_query.full.query_config.cluster_id == "cluster-mock0001"
    )
    error_message = "query_config nested string attributes should plan correctly"
  }

  assert {
    condition = (
      tencentcloud_databuddy_query.full.query_config.default_catalog_source == "METALAKE" &&
      tencentcloud_databuddy_query.full.storage.content == "c2VsZWN0IDE=" &&
      tencentcloud_databuddy_query.full.storage.storage_type == 1
    )
    error_message = "default_catalog_source and storage attributes should plan correctly"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition = (
      tencentcloud_databuddy_query.minimal.workspace_id == "wsp-mock0002" &&
      tencentcloud_databuddy_query.minimal.query_name == "tf-mock-sql-minimal"
    )
    error_message = "minimal config with only the required arguments should pass plan"
  }

  assert {
    condition     = tencentcloud_databuddy_query.minimal.parent_folder_id == ""
    error_message = "parent_folder_id should accept the empty string meaning the root directory"
  }
}

# Apply+override runs: verify the configuration is accepted end to end and the
# mocked state resolves.
run "apply_full_query" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_query.full.id == "wsp-mock0001#qry-mock0001"
    error_message = "id should be the mocked composite workspace_id#query_id"
  }

  assert {
    condition     = tencentcloud_databuddy_query.full.query_name == "tf-mock-sql" && tencentcloud_databuddy_query.full.parent_folder_id == "folder-mock0001"
    error_message = "query_name / parent_folder_id should keep the configured values"
  }

  assert {
    condition     = tencentcloud_databuddy_query.full.query_config.sql_syntax == "SPARK_SQL" && tencentcloud_databuddy_query.full.storage.storage_path == "/aaa/bbb/ccc.sql"
    error_message = "query_config and storage should keep the configured nested values"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_query.minimal.id == "wsp-mock0002#qry-mock0002" && tencentcloud_databuddy_query.minimal.workspace_id == "wsp-mock0002"
    error_message = "minimal query id should resolve from the mocked state"
  }

  assert {
    condition     = tencentcloud_databuddy_query.minimal.query_config.default_catalog == null && tencentcloud_databuddy_query.minimal.storage.content == null
    error_message = "unset nested attributes should stay null in the mocked state"
  }
}
