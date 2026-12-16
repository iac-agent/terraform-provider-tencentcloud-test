provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Query names must not clash with real existing scripts in the workspace, so
  # the prefix provided at execution time gets a fixed suffix.
  query_name = "${var.query_name_prefix}-tfagentflow"
}

# The online test creates only this new DataBuddy SQL script: no existing
# cloud resource is referenced, and `terraform test` destroys it at the end of
# the run (DeleteQuery), leaving no residue in the workspace.
resource "tencentcloud_databuddy_query" "example" {
  workspace_id     = var.workspace_id
  query_name       = local.query_name
  parent_folder_id = var.parent_folder_id

  query_config = {
    sql_syntax = var.sql_syntax
  }

  storage = {
    content      = base64encode(var.sql_content)
    storage_type = 1
  }
}
