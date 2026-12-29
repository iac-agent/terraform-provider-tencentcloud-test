provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_start_training_task (config resource) — online test
#   write  : StartTrainingTask (status = RUNNING) / StopTrainingTask (status = STOPPED)
#   poll   : DescribeTrainingTask until TrainingTaskDetail.Status == desired
#   read   : DescribeTrainingTask (Id [+ TiProjectId])
#
# The resource NEVER creates a training task: it only drives an EXISTING task
# to the desired status, and Destroy is a no-op that leaves the cloud task in
# its current status. The current provider build has no
# tencentcloud_tione_training_task resource, so the task cannot be created by
# this test: its id is a hard dependency (dependencyFields.training_task_id)
# supplied on the "01 执行前置" panel through TF_VAR_training_task_id.
#
# Cost / safety shape:
#   * the dependency task must be an existing STOPPED pay-as-you-go task
#     (POSTPAID_BY_HOUR); the test starts it (compute billing starts), then
#     stops it again in the second run block, so billing is bounded by the
#     run duration and the task is left STOPPED;
#   * no public exposure is configured anywhere (no expose_network_config,
#     no EIP / public CLB / 0.0.0.0/0 ingress);
#   * no cloud resource is created by this configuration; the destroy phase
#     of `terraform test` removes the single managed resource from state
#     without any cloud-side residue.
# ---------------------------------------------------------------------------

resource "tencentcloud_tione_start_training_task" "this" {
  training_task_id = var.training_task_id
  ti_project_id    = var.ti_project_id == "" ? null : var.ti_project_id
  status           = var.desired_status_start

  timeouts {
    create = var.create_timeout
    update = var.create_timeout
  }

  lifecycle {
    precondition {
      condition     = var.training_task_id != ""
      error_message = "training_task_id must be the id of an existing TI-ONE training task (fill it on the dependency panel), got \"\"."
    }

    precondition {
      condition     = var.create_timeout != ""
      error_message = "create_timeout must be a non-empty duration, got \"\"."
    }
  }
}

# Non-circular cross-check (list view through DescribeTrainingTasks, Id
# filter): the task must be visible in its workspace with the same status the
# resource recorded from DescribeTrainingTask.
data "tencentcloud_tione_training_tasks" "this" {
  ti_project_id = var.ti_project_id == "" ? null : var.ti_project_id

  filters = [{
    name     = "Id"
    values   = [var.training_task_id]
    negative = false
    fuzzy    = false
  }]
}

output "resource_id" {
  value = tencentcloud_tione_start_training_task.this.id
}

output "task_status" {
  value = tencentcloud_tione_start_training_task.this.task_status
}
