provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_tione_start_training_task is a Framework action wrapping the
# one-time StartTrainingTask API (tione v20211111). It holds no state and
# exposes no referenceable attributes, so it is declared with an `action`
# block and invoked during apply through lifecycle.action_trigger (see
# terraform_data below), or explicitly with
# `terraform apply -invoke=action.<type>.<label>`.
#
# Authoritative input parameters:
#   id            string Required  -> StartTrainingTask.Id (训练任务ID)
#   ti_project_id string Optional  -> StartTrainingTask.TiProjectId (TI工作空间ID)
#   timeouts { invoke = "15m" }    -> Optional framework timeouts block.

# Full config: both Id and the Optional TiProjectId set.
action "tencentcloud_tione_start_training_task" "full" {
  config {
    id            = "train-mock-0001"
    ti_project_id = "ti-project-mock-0001"
  }
}

# Minimal config: only the Required Id (default workspace).
action "tencentcloud_tione_start_training_task" "minimal" {
  config {
    id = "train-mock-0002"
  }
}

# Custom invoke timeout config.
action "tencentcloud_tione_start_training_task" "with_timeouts" {
  config {
    id            = "train-mock-0003"
    ti_project_id = "ti-project-mock-0002"

    timeouts {
      invoke = "5m"
    }
  }
}

# Built-in trigger resource: creating it invokes the full action above.
resource "terraform_data" "full_trigger" {
  input = "start tione training task (full)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_tione_start_training_task.full]
    }
  }
}

# Built-in trigger resource: creating it invokes the minimal action above.
resource "terraform_data" "minimal_trigger" {
  input = "start tione training task (minimal)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_tione_start_training_task.minimal]
    }
  }
}

# Built-in trigger resource: creating it invokes the custom timeout action.
resource "terraform_data" "timeouts_trigger" {
  input = "start tione training task (timeouts)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_tione_start_training_task.with_timeouts]
    }
  }
}

output "trigger_summary" {
  value = "${length([terraform_data.full_trigger, terraform_data.minimal_trigger, terraform_data.timeouts_trigger])} triggers wired to tencentcloud_tione_start_training_task"
}
