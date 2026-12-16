# Online test for the tencentcloud_databuddy_unbind_workflow_bundle action
# (UnbindWorkflowBundle, databuddy v20260715). No mock override is used: the
# action is invoked against the REAL cloud of the executing account.
#
# An action has no state and no referenceable attributes, so the real-cloud
# verification is the apply itself: the UnbindWorkflowBundle call must return
# success, otherwise the action_trigger's on_failure = halt fails the run. The
# asserts verify that the trigger resource was created (i.e. the invocation
# really fired) and that the trigger wiring echoes the intended operation.
#
# Cloud-side effect (documented in variables.tf): the workflow bundle binding of
# var.workflow_id in var.workspace_id is removed. No cloud resource is created
# or deleted, so `terraform test` leaves no residue behind.

run "unbind_workflow_bundle" {
  command = apply

  # The trigger resource was created, so the unbind invocation of the action
  # fired against the real cloud.
  assert {
    condition     = terraform_data.unbind_trigger.id != null && terraform_data.unbind_trigger.id != ""
    error_message = "trigger resource should have been created so the unbind action fired"
  }

  assert {
    condition     = terraform_data.unbind_trigger.input == "unbind databuddy workflow bundle"
    error_message = "trigger resource input should match the unbind operation configuration"
  }

  assert {
    condition     = terraform_data.unbind_trigger.output == "unbind databuddy workflow bundle"
    error_message = "trigger resource output should echo the unbind operation input"
  }
}

# Second run shares the state of the first one: the trigger resource already
# exists, so it is a no-op apply that does not re-invoke the action, and the
# action config (workspace_id + workflow_id) stays accepted by the schema.
run "reapply_no_reinvoke" {
  command = apply

  assert {
    condition     = terraform_data.unbind_trigger.id != null && terraform_data.unbind_trigger.id != ""
    error_message = "trigger resource should still exist after the second apply"
  }

  assert {
    condition     = terraform_data.unbind_trigger.output == "unbind databuddy workflow bundle"
    error_message = "trigger resource output should stay untouched by the second apply"
  }
}
