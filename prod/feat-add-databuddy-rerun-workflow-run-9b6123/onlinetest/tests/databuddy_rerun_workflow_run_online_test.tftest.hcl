# Online test for the tencentcloud_databuddy_rerun_workflow_run action
# (RerunWorkflowRun, databuddy v20260715). No mock override is used: the action
# is invoked against the REAL cloud of the executing account.
#
# An action has no state and no referenceable attributes, so the real-cloud
# verification is the apply itself: the RerunWorkflowRun call with the four
# Required inputs (workspace_id / workflow_id / workflow_run_id / run_type) must
# return success, otherwise the apply fails with the action's error diagnostic.
# The asserts verify that the trigger resource was created (i.e. the
# invocation really fired) and that the trigger wiring echoes the intended
# operation.
#
# Cloud-side effect (documented in variables.tf): a new rerun of
# var.workflow_run_id in var.workflow_id / var.workspace_id is triggered. No
# cloud resource is created or deleted by Terraform, so `terraform test` leaves
# no residue behind.

run "rerun_workflow_run" {
  command = apply

  # The trigger resource was created, so the rerun invocation of the action
  # fired against the real cloud.
  assert {
    condition     = terraform_data.rerun_trigger.id != null && terraform_data.rerun_trigger.id != ""
    error_message = "trigger resource should have been created so the rerun action fired"
  }

  assert {
    condition     = terraform_data.rerun_trigger.input == "rerun databuddy workflow run"
    error_message = "trigger resource input should match the rerun operation configuration"
  }

  assert {
    condition     = terraform_data.rerun_trigger.output == "rerun databuddy workflow run"
    error_message = "trigger resource output should echo the rerun operation input"
  }
}

# Second run shares the state of the first one: the trigger resource already
# exists, so it is a no-op apply that does not re-invoke the action (the rerun
# is NOT triggered a second time), and the action config (workspace_id /
# workflow_id / workflow_run_id / run_type) stays accepted by the schema.
run "reapply_no_reinvoke" {
  command = apply

  assert {
    condition     = terraform_data.rerun_trigger.id != null && terraform_data.rerun_trigger.id != ""
    error_message = "trigger resource should still exist after the second apply"
  }

  assert {
    condition     = terraform_data.rerun_trigger.output == "rerun databuddy workflow run"
    error_message = "trigger resource output should stay untouched by the second apply"
  }
}
