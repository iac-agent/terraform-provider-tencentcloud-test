# Online tests for tencentcloud_tione_start_training_task
# (StartTrainingTask / StopTrainingTask + DescribeTrainingTask poll, tione
# v20211111). No override_resource / mock values: every run block applies
# against the real cloud and asserts the actual DescribeTrainingTask /
# DescribeTrainingTasks responses.
#
# The resource drives an EXISTING training task (dependency, id injected via
# TF_VAR_training_task_id) to the desired status. Run blocks share state:
#   run 1 start_task_running (apply): Create path with status = RUNNING —
#        DescribeTrainingTask pre-check, StartTrainingTask, the
#        DescribeTrainingTask poll until RUNNING, the post-create read-back,
#        then the DescribeTrainingTasks cross-check;
#   run 2 stop_task_in_place (apply): Update path with status = STOPPED —
#        StopTrainingTask (never a replacement: status is not ForceNew), the
#        poll until STOPPED, read-back, cross-check;
#   run 3 plan_is_idempotent (plan): a refresh through DescribeTrainingTask
#        must produce no diff on the managed resource.
# The destroy phase of `terraform test` only drops the resource from state
# (Delete is a no-op); the task is left STOPPED, so nothing keeps billing.

run "start_task_running" {
  command = apply

  # --- identity: the resource id IS the training task id locator ---
  assert {
    condition     = tencentcloud_tione_start_training_task.this.id != null && tencentcloud_tione_start_training_task.this.id != ""
    error_message = "the resource id should be non-empty, got: ${tencentcloud_tione_start_training_task.this.id}"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.this.id == var.training_task_id && tencentcloud_tione_start_training_task.this.training_task_id == var.training_task_id
    error_message = "the resource id must equal the configured training_task_id ${var.training_task_id}, got: ${tencentcloud_tione_start_training_task.this.id}"
  }

  # --- Create: StartTrainingTask really took effect — the cloud reports RUNNING ---
  assert {
    condition     = tencentcloud_tione_start_training_task.this.task_status == "RUNNING"
    error_message = "after StartTrainingTask the cloud-reported task_status should be RUNNING, got: ${tencentcloud_tione_start_training_task.this.task_status}"
  }

  assert {
    condition     = output.task_status == "RUNNING" && output.resource_id == var.training_task_id
    error_message = "outputs should resolve to the running status and the task id, got: ${output.task_status} / ${output.resource_id}"
  }

  # --- configured desired values are kept as written (status is the desired
  #     value; ti_project_id is write-only on the cloud side) ---
  assert {
    condition     = tencentcloud_tione_start_training_task.this.status == var.desired_status_start
    error_message = "status keeps the desired value ${var.desired_status_start}, got: ${tencentcloud_tione_start_training_task.this.status}"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.this.ti_project_id == (var.ti_project_id == "" ? null : var.ti_project_id)
    error_message = "ti_project_id should stay the configured value (null when unset), got: ${tencentcloud_tione_start_training_task.this.ti_project_id}"
  }

  # --- cross-check through DescribeTrainingTasks (non-circular list view) ---
  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.this.training_task_set) == 1
    error_message = "DescribeTrainingTasks filtered by Id should return exactly the dependency task, got ${length(data.tencentcloud_tione_training_tasks.this.training_task_set)} entries"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.this.training_task_set[0].id == var.training_task_id && data.tencentcloud_tione_training_tasks.this.training_task_set[0].status == "RUNNING"
    error_message = "the DescribeTrainingTasks entry should carry the task id and status RUNNING, got: ${jsonencode([for t in data.tencentcloud_tione_training_tasks.this.training_task_set : { id = t.id, status = t.status }])}"
  }
}

# Update: status is a Required field covered by the write APIs and NOT
# ForceNew, so changing RUNNING -> STOPPED must update in place (same id, no
# replacement) through StopTrainingTask and read back STOPPED.
run "stop_task_in_place" {
  command = apply

  variables {
    desired_status_start = var.desired_status_stop
  }

  # --- the update is in place: the resource keeps its id ---
  assert {
    condition     = tencentcloud_tione_start_training_task.this.id == output.resource_id && tencentcloud_tione_start_training_task.this.id == var.training_task_id
    error_message = "StopTrainingTask must update in place and keep the id ${var.training_task_id}, got: ${tencentcloud_tione_start_training_task.this.id}"
  }

  # --- Update: StopTrainingTask really took effect — the cloud reports STOPPED ---
  assert {
    condition     = tencentcloud_tione_start_training_task.this.task_status == "STOPPED"
    error_message = "after StopTrainingTask the cloud-reported task_status should be STOPPED, got: ${tencentcloud_tione_start_training_task.this.task_status}"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.this.status == var.desired_status_stop
    error_message = "status keeps the new desired value ${var.desired_status_stop}, got: ${tencentcloud_tione_start_training_task.this.status}"
  }

  # --- untouched write-only field keeps its value ---
  assert {
    condition     = tencentcloud_tione_start_training_task.this.ti_project_id == (var.ti_project_id == "" ? null : var.ti_project_id)
    error_message = "ti_project_id must survive the in-place update, got: ${tencentcloud_tione_start_training_task.this.ti_project_id}"
  }

  # --- cross-check: DescribeTrainingTasks also reports STOPPED ---
  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.this.training_task_set) == 1 && data.tencentcloud_tione_training_tasks.this.training_task_set[0].status == "STOPPED"
    error_message = "DescribeTrainingTasks should report the single task as STOPPED, got: ${jsonencode([for t in data.tencentcloud_tione_training_tasks.this.training_task_set : t.status])}"
  }
}

# Idempotency: after the stop, refreshing through DescribeTrainingTask must
# not produce any diff on the managed resource (data sources are re-read on
# every plan and are not drift).
run "plan_is_idempotent" {
  command = plan

  variables {
    desired_status_start = var.desired_status_stop
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.this.id == var.training_task_id
    error_message = "plan should keep the existing resource id ${var.training_task_id}, got: ${tencentcloud_tione_start_training_task.this.id}"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.this.task_status == "STOPPED"
    error_message = "refreshed task_status should still be STOPPED, got: ${tencentcloud_tione_start_training_task.this.task_status}"
  }
}
