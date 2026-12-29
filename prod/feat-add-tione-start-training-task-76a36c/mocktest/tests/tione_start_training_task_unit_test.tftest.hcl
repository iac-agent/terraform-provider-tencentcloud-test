# Mock tests for tencentcloud_tione_start_training_task (config resource).
#
# Schema per the authoritative resource data:
#   training_task_id string Required (ForceNew)
#   status           string Required, OneOf RUNNING / STOPPED
#   ti_project_id    string Optional
#   task_status      string Computed
#   id               string Computed (== training_task_id)
#   timeouts         block  Optional
#
# override_resource values are self-chosen mocks; assertions focus on the
# configuration being accepted by the provider schema, Optional defaults and
# the ForceNew / Computed markers, and outputs / references resolving.

override_resource {
  target = tencentcloud_tione_start_training_task.start

  values = {
    id          = "train-mock-0001"
    task_status = "RUNNING"
  }
}

override_resource {
  target = tencentcloud_tione_start_training_task.stop_minimal

  values = {
    id          = "train-mock-0002"
    task_status = "STOPPED"
  }
}

# Full configuration (status + Optional ti_project_id + timeouts block) is
# accepted by the provider schema at plan time.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_tione_start_training_task.start.training_task_id == "train-mock-0001" && tencentcloud_tione_start_training_task.start.status == "RUNNING"
    error_message = "required arguments training_task_id and status should be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.start.ti_project_id == "prj-mock-0001" && tencentcloud_tione_start_training_task.start.timeouts.create == "45m" && tencentcloud_tione_start_training_task.start.timeouts.update == "30m"
    error_message = "optional ti_project_id and the timeouts block should plan correctly"
  }
}

# Optional arguments omitted: ti_project_id must be null (plain Optional, not
# Computed) and the Required-only configuration must pass plan.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_tione_start_training_task.stop_minimal.training_task_id == "train-mock-0002" && tencentcloud_tione_start_training_task.stop_minimal.status == "STOPPED"
    error_message = "minimal config with only required arguments should pass plan"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.stop_minimal.ti_project_id == null
    error_message = "omitted optional ti_project_id should stay null (Optional, not Computed)"
  }
}

# Apply under override: the config is accepted end-to-end, the Computed id
# equals the locator input and the mocked cloud-reported task_status is
# surfaced through outputs.
run "apply_start_task" {
  command = apply

  assert {
    condition     = tencentcloud_tione_start_training_task.start.id == "train-mock-0001" && tencentcloud_tione_start_training_task.start.id == tencentcloud_tione_start_training_task.start.training_task_id
    error_message = "resource id should equal the training_task_id locator"
  }

  assert {
    condition     = output.start_id == "train-mock-0001" && output.start_task_status == "RUNNING"
    error_message = "outputs should resolve to the mocked id / task_status"
  }

  assert {
    condition     = tencentcloud_tione_start_training_task.stop_minimal.id == "train-mock-0002" && output.stop_id == "train-mock-0002"
    error_message = "minimal resource id and output should resolve"
  }
}
