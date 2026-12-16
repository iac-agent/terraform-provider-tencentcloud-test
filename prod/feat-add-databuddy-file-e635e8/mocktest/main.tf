provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full DataBuddy code file: every Optional argument covered by
# CreateFile / UpdateFile, including the nested file_config and storage
# objects. Mock tests never call the real cloud API.
resource "tencentcloud_databuddy_file" "full" {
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

  bundle_id  = "bundle-mock-0001"
  bundle_info = "{\"bundle\":\"mock\"}"

  storage = {
    storage_type = 0
    storage_path = "/etl/daily/tf-mock-etl.py"
    content      = "print('hello databuddy')"
  }

  extract_archive = false
}

# Minimal file: only the required create arguments (workspace_id + file_name);
# every optional attribute stays unset.
resource "tencentcloud_databuddy_file" "minimal" {
  workspace_id = "ws-mock-0002"
  file_name    = "tf-mock-minimal.sql"
}
