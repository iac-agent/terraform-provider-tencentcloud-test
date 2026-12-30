# Online tests for the tencentcloud_tione_start_training_task action
# (StartTrainingTask + DescribeTrainingTask poll, tione v20211111). No
# override_resource / mock values: every run block applies against the real
# cloud and asserts the actual responses.
#
# The action holds no state and exposes no referenceable attributes (it is a
# one-time invoke), so the real-cloud verification is the apply itself:
# StartTrainingTask must return success and the built-in DescribeTrainingTask
# poll must observe the task reach RUNNING / SUCCEED, otherwise the action
# fails and the action_trigger's on_failure = halt fails the run.
#
# The training task being started is an EXISTING dependency
# (dependencyFields.training_task_id, injected as TF_VAR_training_task_id from
# the "01 执行前置" panel); the action never creates a task.

run "invoke_start_training_task" {
  command = apply

  # The trigger resource was created, so the start invocation of the action
  # fired against the real cloud and StartTrainingTask + the DescribeTrainingTask
  # poll succeeded (any API error halts the run through on_failure = halt).
  assert {
    condition     = terraform_data.start_trigger.id != null && terraform_data.start_trigger.id != ""
    error_message = "trigger resource should have been created so the start action fired against the real cloud"
  }

  assert {
    condition     = terraform_data.start_trigger.input == "start tione training task ${var.training_task_id}"
    error_message = "trigger resource input should echo the started training task id ${var.training_task_id}, got: ${terraform_data.start_trigger.input}"
  }

  assert {
    condition     = terraform_data.start_trigger.output == "start tione training task ${var.training_task_id}"
    error_message = "trigger resource output should echo its input, i.e. the action_trigger wiring worked end to end, got: ${terraform_data.start_trigger.output}"
  }

  # The dependency locator (id [+ ti_project_id]) is passed through unchanged.
  assert {
    condition     = output.training_task_id == var.training_task_id
    error_message = "the training task id passed to the action should be the dependency id ${var.training_task_id}, got: ${output.training_task_id}"
  }

  assert {
    condition     = output.ti_project_id == (var.ti_project_id == "" ? null : var.ti_project_id)
    error_message = "ti_project_id should stay the configured value (null when unset), got: ${output.ti_project_id}"
  }
}

# Second run shares the state of the first one: the trigger resource already
# exists, so it is a no-op apply that does NOT re-invoke the action (an
# already-running training task must not be started a second time — the cloud
# rejects a duplicate start), and the action config (training_task_id /
# ti_project_id / timeouts.invoke) stays accepted by the schema.
run "reapply_no_reinvoke" {
  command = apply

  assert {
    condition     = terraform_data.start_trigger.id != null && terraform_data.start_trigger.id != ""
    error_message = "trigger resource should still exist after the second apply"
  }

  assert {
    condition     = terraform_data.start_trigger.output == "start tione training task ${var.training_task_id}"
    error_message = "trigger resource output should stay untouched by the second apply (no second StartTrainingTask call), got: ${terraform_data.start_trigger.output}"
  }
}
