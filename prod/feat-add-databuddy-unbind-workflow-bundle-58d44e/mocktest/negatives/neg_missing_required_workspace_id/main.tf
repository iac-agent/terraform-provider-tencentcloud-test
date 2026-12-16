provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `workspace_id` is a Required argument of
# tencentcloud_databuddy_unbind_workflow_bundle (UnbindWorkflowBundle.
# WorkspaceId, Required in the authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
action "tencentcloud_databuddy_unbind_workflow_bundle" "neg_workspace_id" {
  config {
    # workspace_id intentionally omitted.
    workflow_id = "wf-mock-0001"
  }
}
