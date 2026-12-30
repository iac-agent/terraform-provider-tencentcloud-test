provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_tione_stop_training_task is a Framework action wrapping the
# one-time StopTrainingTask API (id locates the existing training task,
# ti_project_id optionally selects a non-default workspace). It holds no state
# and exposes no referenceable attributes, so it is declared with an `action`
# block and invoked during apply through lifecycle.action_trigger (see
# terraform_data below), or explicitly with
# `terraform apply -invoke=action.<type>.<label>`.

# Full config: every Optional argument set (ti_project_id and the timeouts
# block with the single optional `invoke` attribute).
action "tencentcloud_tione_stop_training_task" "full" {
  config {
    id            = "train-23091792777383936"
    ti_project_id = "tf-example-project"

    timeouts {
      invoke = "15m"
    }
  }
}

# Minimal config: only the Required argument (id).
action "tencentcloud_tione_stop_training_task" "minimal" {
  config {
    id = "train-23091792777383937"
  }
}

# Built-in trigger resource: creating it invokes the full action above.
resource "terraform_data" "full_trigger" {
  input = "stop tione training task (full)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_tione_stop_training_task.full]
    }
  }
}

# Built-in trigger resource: creating it invokes the minimal action above.
resource "terraform_data" "minimal_trigger" {
  input = "stop tione training task (minimal)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_tione_stop_training_task.minimal]
    }
  }
}
