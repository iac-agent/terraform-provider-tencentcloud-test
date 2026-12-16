provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `workspace_id` is a Required argument of
# tencentcloud_databuddy_rerun_workflow_run (RerunWorkflowRun.WorkspaceId, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
action "tencentcloud_databuddy_rerun_workflow_run" "neg_workspace_id" {
  config {
    # workspace_id intentionally omitted.
    workflow_id     = "wf-neg0001"
    workflow_run_id = "wfr-neg0001"
    run_type        = 1
  }
}
