provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `workspace_id` is a Required argument of
# tencentcloud_databuddy_query (CreateQuery.WorkspaceId, Required).
resource "tencentcloud_databuddy_query" "neg_workspace_id" {
  # workspace_id intentionally omitted.
  query_name       = "tf-neg-sql"
  parent_folder_id = ""
}
