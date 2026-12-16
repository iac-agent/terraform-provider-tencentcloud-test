provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `workspace_id` is a Required argument of
# tencentcloud_databuddy_workflow (CreateWorkflow.WorkspaceId, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_databuddy_workflow" "neg_workspace_id" {
  # workspace_id intentionally omitted.
  base_info = {
    workflow_name = "tf-mock-neg-workspace-id"
  }
}
