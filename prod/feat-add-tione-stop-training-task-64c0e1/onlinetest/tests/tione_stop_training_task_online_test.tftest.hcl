# Online tests for the tencentcloud_tione_stop_training_task action
# (StopTrainingTask + DescribeTrainingTask async wait, tione v20211111).
# No override_resource / mock values are used: every run block applies
# against the real cloud and asserts the real DescribeTrainingTasks /
# DescribeTrainingTask responses.
#
# The action holds no state and exposes no referenceable attributes, so the
# real-cloud verification is: the trigger fires the action during apply (any
# StopTrainingTask / wait error fails the apply through the action's error
# diagnostic), and a non-circular cross-check through the
# tencentcloud_tione_training_tasks data source (DescribeTrainingTasks, Id
# filter) reports the task as STOPPED.
#
# Dependency: the task is self-created (minimal postpaid shape, destroyed at
# the end of the run) unless the user filled training_task_id on the
# 「01 执行前置」 panel.
#
#   run 1 stop_training_task (apply): Invoke path — StopTrainingTask is called
#          with id (+ optional ti_project_id), the DescribeTrainingTask wait
#          settles at STOPPED, the trigger resource is created and the
#          DescribeTrainingTasks cross-check reports STOPPED;
#   run 2 reapply_is_stable (apply): repeating the apply does not re-invoke
#          the one-time action (the trigger already exists) and the refreshed
#          cross-check still reports STOPPED (idempotent stop, no drift).

run "stop_training_task" {
  command = apply

  # --- the trigger resource was created, so the action really fired ---
  assert {
    condition     = terraform_data.stop_trigger.id != null && terraform_data.stop_trigger.id != ""
    error_message = "stop trigger resource should have been created so the stop action fired, got: ${terraform_data.stop_trigger.id}"
  }

  assert {
    condition     = terraform_data.stop_trigger.input == "stop tione training task" && terraform_data.stop_trigger.output == "stop tione training task"
    error_message = "trigger input/output should echo the configured stop operation"
  }

  # --- outputs resolve to the trigger id and the stopped training task id ---
  assert {
    condition     = output.trigger_id == terraform_data.stop_trigger.id && output.training_task_id == local.training_task_id
    error_message = "outputs should resolve to the trigger id and the stopped training task id ${local.training_task_id}, got: ${output.trigger_id} / ${output.training_task_id}"
  }

  # --- non-circular cross-check through DescribeTrainingTasks (Id filter):
  #     the task exists and its cloud-reported status is STOPPED after the
  #     action's StopTrainingTask + DescribeTrainingTask wait completed ---
  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.stopped.training_task_set) == 1
    error_message = "DescribeTrainingTasks filtered by Id should return exactly the stopped task, got ${length(data.tencentcloud_tione_training_tasks.stopped.training_task_set)} entries"
  }

  assert {
    condition     = try(data.tencentcloud_tione_training_tasks.stopped.training_task_set[0].id, "") == local.training_task_id
    error_message = "the DescribeTrainingTasks entry should carry the target training task id ${local.training_task_id}, got: ${jsonencode(try([for t in data.tencentcloud_tione_training_tasks.stopped.training_task_set : t.id], []))}"
  }

  assert {
    condition     = try(data.tencentcloud_tione_training_tasks.stopped.training_task_set[0].status, "") == "STOPPED"
    error_message = "after StopTrainingTask the cloud-reported status should be STOPPED, got: ${jsonencode(try([for t in data.tencentcloud_tione_training_tasks.stopped.training_task_set : t.status], []))}"
  }

  # --- when the task was self-created, its cloud-read name / charge_type must
  #     match the configured values (only checked on the self-created branch) ---
  assert {
    condition     = var.training_task_id != "" || try(data.tencentcloud_tione_training_tasks.stopped.training_task_set[0].name, "") == var.task_name
    error_message = "the self-created training task should read back its configured name ${var.task_name}, got: ${jsonencode(try([for t in data.tencentcloud_tione_training_tasks.stopped.training_task_set : t.name], []))}"
  }

  assert {
    condition     = var.training_task_id != "" || try(data.tencentcloud_tione_training_tasks.stopped.training_task_set[0].charge_type, "") == var.charge_type
    error_message = "the self-created training task should read back charge_type ${var.charge_type}, got: ${jsonencode(try([for t in data.tencentcloud_tione_training_tasks.stopped.training_task_set : t.charge_type], []))}"
  }
}

# Second run shares state with the first one: the trigger resource already
# exists, so the one-time action is NOT invoked a second time (no extra cloud
# call) and the refreshed cross-check still reports STOPPED.
run "reapply_is_stable" {
  command = apply

  assert {
    condition     = terraform_data.stop_trigger.id != null && terraform_data.stop_trigger.id != ""
    error_message = "stop trigger resource should still exist after the second apply, got: ${terraform_data.stop_trigger.id}"
  }

  assert {
    condition     = terraform_data.stop_trigger.output == "stop tione training task"
    error_message = "trigger output should stay untouched by the second apply, got: ${terraform_data.stop_trigger.output}"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.stopped.training_task_set) == 1 && try(data.tencentcloud_tione_training_tasks.stopped.training_task_set[0].status, "") == "STOPPED"
    error_message = "the refreshed DescribeTrainingTasks view should still report the single task as STOPPED, got: ${jsonencode(try([for t in data.tencentcloud_tione_training_tasks.stopped.training_task_set : t.status], []))}"
  }
}
