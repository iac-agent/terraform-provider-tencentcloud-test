provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `base_info` is a Required argument of
# tencentcloud_databuddy_workflow (CreateWorkflow.BaseInfo, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_databuddy_workflow" "neg_base_info" {
  workspace_id = "ws-neg0001"
  # base_info intentionally omitted.
}
