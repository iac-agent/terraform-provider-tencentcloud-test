provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_start_training_task (action, tione v20211111) — online
# test.
#   write : StartTrainingTask(Id [+ TiProjectId])
#   poll  : DescribeTrainingTask until TrainingTaskDetail.Status is RUNNING
#           (built into the action's WaitTioneTrainingTaskStartResult, default
#           timeout 15m, overridable through timeouts.invoke)
#   read  : DescribeTrainingTask (the same polling API)
#
# The action NEVER creates a training task: it only starts an EXISTING task
# (StartTrainingTask.Id is Required) and holds no state / exposes no
# referenceable attributes. The training task id is therefore a HARD
# dependency (dependencyFields.training_task_id), injected as
# TF_VAR_training_task_id from the "01 执行前置" panel; the empty default is
# rejected by the precondition below so a missing dependency fails fast at
# plan time, before any cloud API call.
#
# Cost / safety shape:
#   * the dependency task must be an existing STOPPED training task; the test
#     starts it (compute billing starts, so the task should be a cheap
#     pay-as-you-go POSTPAID_BY_HOUR task) and does not stop it afterwards —
#     stop it from the console if billing must be stopped. The action itself
#     creates no cloud resource, so `terraform test` leaves no residue;
#   * no public exposure is configured anywhere (no EIP / public CLB /
#     0.0.0.0/0 ingress);
#   * repeated invocation is rejected by the cloud (an already-running task
#     cannot be started again), and the trigger resource only fires the
#     action on after_create, so a second apply does NOT re-invoke it.
# ---------------------------------------------------------------------------

action "tencentcloud_tione_start_training_task" "start" {
  config {
    id            = var.training_task_id
    ti_project_id = var.ti_project_id == "" ? null : var.ti_project_id

    timeouts {
      invoke = var.invoke_timeout
    }
  }
}

# Built-in trigger resource: creating it invokes the action above. Any API
# error (or a poll that never reaches RUNNING within the timeout) fails the
# action and therefore fails the apply.
resource "terraform_data" "start_trigger" {
  input = "start tione training task ${var.training_task_id}"

  lifecycle {
    action_trigger {
      events  = [after_create]
      actions = [action.tencentcloud_tione_start_training_task.start]
    }

    precondition {
      condition     = var.training_task_id != ""
      error_message = "training_task_id must be the id of an existing TI-ONE training task (fill it on the dependency panel), got \"\"."
    }

    precondition {
      condition     = var.invoke_timeout != ""
      error_message = "invoke_timeout must be a non-empty duration (e.g. 30m), got \"\"."
    }
  }
}

output "training_task_id" {
  value = var.training_task_id
}

output "ti_project_id" {
  value = var.ti_project_id == "" ? null : var.ti_project_id
}
