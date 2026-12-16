provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_rerun_workflow_run is a Framework action: a one-time
# RerunWorkflowRun invocation (databuddy v20260715) that reruns the workflow run
# located by workspace_id + workflow_id + workflow_run_id with the given
# run_type. An action holds no state and exposes no referenceable attributes,
# so the online verification is that the real cloud call succeeds (any API
# error fails the apply) and the action_trigger wiring fires it end to end.
#
# The test only reruns the workflow run explicitly provided at execution time:
# it creates no cloud resource and references no pre-existing resource, so
# `terraform test` destroys the terraform_data trigger afterwards, leaving no
# residue behind.

action "tencentcloud_databuddy_rerun_workflow_run" "rerun" {
  config {
    workspace_id    = var.workspace_id
    workflow_id     = var.workflow_id
    workflow_run_id = var.workflow_run_id
    run_type        = var.run_type
  }
}

# Built-in trigger resource: creating it invokes the action above.
resource "terraform_data" "rerun_trigger" {
  input = "rerun databuddy workflow run"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_databuddy_rerun_workflow_run.rerun]
    }
  }
}
