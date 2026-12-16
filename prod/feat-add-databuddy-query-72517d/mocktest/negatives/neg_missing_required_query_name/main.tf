provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `query_name` is a Required argument of
# tencentcloud_databuddy_query (CreateQuery.QueryName, Required).
resource "tencentcloud_databuddy_query" "neg_query_name" {
  # query_name intentionally omitted.
  workspace_id     = "wsp-neg0001"
  parent_folder_id = ""
}
