provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Dependency task: an existing id filled on the 「01 执行前置」 step wins,
  # otherwise the dedicated minimal training task self-created below is used.
  training_task_id = var.training_task_id != "" ? var.training_task_id : tencentcloud_tione_training_task.this[0].id

  ti_project_id = var.ti_project_id == "" ? null : var.ti_project_id
}

# ---------------------------------------------------------------------------
# Dependency resource (self-created unless the user filled training_task_id):
# the existing TI-ONE training task the action stops. Cheapest form: exactly
# one billed resource, a single WORKER node of the smallest documented
# postpaid specification (TI.S.LARGE.POST, 4C8G), POSTPAID_BY_HOUR, no public
# exposure, no pre-existing account resource referenced. `terraform test`
# destroys it at the end of the run (DeleteTrainingTask), leaving no residue.
# ---------------------------------------------------------------------------

resource "tencentcloud_tione_training_task" "this" {
  count = var.training_task_id == "" ? 1 : 0

  name             = var.task_name
  charge_type      = var.charge_type
  ti_project_id    = local.ti_project_id

  resource_config_infos = [
    {
      role          = "WORKER"
      instance_type = var.instance_type
      instance_num  = 1
    },
  ]

  start_cmd_info = {
    start_cmd = var.start_cmd
  }

  timeouts {
    create = var.create_timeout
  }

  lifecycle {
    precondition {
      condition     = var.task_name != ""
      error_message = "task_name must be a non-empty legal training task name (got \"\")."
    }

    precondition {
      condition     = var.charge_type != ""
      error_message = "charge_type must be provided (POSTPAID_BY_HOUR for the cheapest online run, got \"\")."
    }

    precondition {
      condition     = var.instance_type != ""
      error_message = "instance_type must be provided (TI.S.LARGE.POST is the smallest documented spec, got \"\")."
    }

    precondition {
      condition     = var.start_cmd != ""
      error_message = "start_cmd must be a non-empty minimal startup command, got \"\"."
    }

    precondition {
      condition     = var.create_timeout != ""
      error_message = "create_timeout must be a non-empty duration, got \"\"."
    }
  }
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_stop_training_task (action):
#   Invoke -> StopTrainingTask (id, optional ti_project_id) then polls
#             DescribeTrainingTask until TrainingTaskDetail.Status == STOPPED.
# The action holds no state and exposes no referenceable attributes; it is
# fired through the terraform_data lifecycle.action_trigger below; any real
# cloud API error fails the apply through the action's error diagnostic.
# ---------------------------------------------------------------------------

action "tencentcloud_tione_stop_training_task" "stop" {
  config {
    id            = local.training_task_id
    ti_project_id = local.ti_project_id

    timeouts {
      invoke = var.invoke_timeout
    }
  }
}

resource "terraform_data" "stop_trigger" {
  input = "stop tione training task"

  depends_on = [tencentcloud_tione_training_task.this]

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_tione_stop_training_task.stop]
    }

    precondition {
      condition     = var.invoke_timeout != ""
      error_message = "invoke_timeout must be a non-empty duration, got \"\"."
    }
  }
}

# Non-circular cross-check through DescribeTrainingTasks (Id filter): after
# the action's StopTrainingTask + wait finished, the task must be visible in
# its workspace with status STOPPED.
data "tencentcloud_tione_training_tasks" "stopped" {
  ti_project_id = local.ti_project_id

  filters = [{
    name     = "Id"
    values   = [local.training_task_id]
    negative = false
    fuzzy    = false
  }]

  depends_on = [terraform_data.stop_trigger]
}

output "training_task_id" {
  value = local.training_task_id
}

output "trigger_id" {
  value = terraform_data.stop_trigger.id
}
