provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_rerun_workflow_run is a Framework action wrapping the
# one-time RerunWorkflowRun API (workspace_id / workflow_id / workflow_run_id /
# run_type locate the run to rerun). It holds no state and exposes no
# referenceable attributes, so it is declared with an `action` block and invoked
# during apply through lifecycle.action_trigger (see terraform_data below), or
# explicitly with `terraform apply -invoke=action.<type>.<label>`.

# Full config: every Optional argument set (advanced_params nested list,
# task_ids string list, scheduled_time_config nested object).
action "tencentcloud_databuddy_rerun_workflow_run" "full" {
  config {
    workspace_id    = "ws-mock-0001"
    workflow_id     = "wf-mock-0001"
    workflow_run_id = "wfr-mock-0001"
    run_type        = 2

    advanced_params = [
      {
        param_key   = "key1"
        param_value = "value1"
      },
    ]

    task_ids = ["task-mock-0001", "task-mock-0002"]

    scheduled_time_config = {
      scheduled_time_zone = "Asia/Shanghai"
      start_time          = "1788228057000"
      end_time            = "1788400857000"
      cycle_type          = "DAY_CYCLE"
      cycle_num           = 1
    }
  }
}

# Minimal config: only the four Required arguments
# (workspace_id, workflow_id, workflow_run_id, run_type).
action "tencentcloud_databuddy_rerun_workflow_run" "minimal" {
  config {
    workspace_id    = "ws-mock-0002"
    workflow_id     = "wf-mock-0002"
    workflow_run_id = "wfr-mock-0002"
    run_type        = 1
  }
}

# Built-in trigger resource: creating it invokes the full action above.
resource "terraform_data" "full_trigger" {
  input = "rerun databuddy workflow run (full)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_databuddy_rerun_workflow_run.full]
    }
  }
}

# Built-in trigger resource: creating it invokes the minimal action above.
resource "terraform_data" "minimal_trigger" {
  input = "rerun databuddy workflow run (minimal)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_databuddy_rerun_workflow_run.minimal]
    }
  }
}
