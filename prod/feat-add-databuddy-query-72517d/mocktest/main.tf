provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# DataBuddy SQL script with the full optional configuration body.
resource "tencentcloud_databuddy_query" "full" {
  workspace_id     = "wsp-mock0001"
  query_name       = "tf-mock-sql"
  parent_folder_id = "folder-mock0001"

  query_config = {
    default_catalog      = "catalog_mock"
    default_schema       = "schema_mock"
    sql_syntax           = "SPARK_SQL"
    cluster_id           = "cluster-mock0001"
    resource_id          = "resource-mock0001"
    advance_config       = "eyJhIjoxfQ=="
    extra_params         = "{\"k\":\"v\"}"
    params               = "{\"p\":1}"
    default_catalog_source = "METALAKE"
  }

  storage = {
    content      = "c2VsZWN0IDE="
    storage_path = "/aaa/bbb/ccc.sql"
    storage_type = 1
  }
}

# DataBuddy SQL script with only the required arguments; query_config and
# storage are Optional+Computed and must be accepted when omitted.
resource "tencentcloud_databuddy_query" "minimal" {
  workspace_id     = "wsp-mock0002"
  query_name       = "tf-mock-sql-minimal"
  parent_folder_id = ""
}
