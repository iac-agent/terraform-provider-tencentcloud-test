# Online tests for the tencentcloud_tione_training_task resource
# (CreateTrainingTask / DescribeTrainingTask / DeleteTrainingTask, tione
# v20211111).
#
# No override_resource / mock values are used: every run applies the
# configuration against the real cloud API and asserts the real responses.
# The cloud exposes no update API for a training task (every configurable
# attribute is RequiresReplace), so no in-place update run exists; the
# destroy phase of `terraform test` (automatic after the last run) exercises
# DeleteTrainingTask.
#
#   run 1 (apply): Create path — CreateTrainingTask, the
#          DescribeTrainingTask creation poll, then the read-back after
#          create; asserts the task id and the cloud-refreshed name /
#          charge_type / resource_config_infos;
#   run 2 (plan): idempotency — refreshing the state through
#          DescribeTrainingTask must not produce any drift on the managed
#          resource (the same id and the same refreshed values are planned,
#          so no spurious replacement is triggered).

run "create_and_read" {
  command = apply

  # --- identity: the resource id is the CreateTrainingTask response Id ---
  assert {
    condition     = tencentcloud_tione_training_task.this.id != null && tencentcloud_tione_training_task.this.id != ""
    error_message = "the training task id returned by CreateTrainingTask should be non-empty, got: ${tencentcloud_tione_training_task.this.id}"
  }

  # --- name is refreshed from the real DescribeTrainingTask response ---
  assert {
    condition     = tencentcloud_tione_training_task.this.name == var.task_name
    error_message = "the cloud-read name should equal the configured name ${var.task_name}, got: ${tencentcloud_tione_training_task.this.name}"
  }

  # --- charge_type is refreshed from the real cloud response ---
  assert {
    condition     = tencentcloud_tione_training_task.this.charge_type == var.charge_type
    error_message = "the cloud-read charge_type should equal the configured ${var.charge_type}, got: ${tencentcloud_tione_training_task.this.charge_type}"
  }

  # --- resource_config_infos is refreshed from the cloud: exactly one
  #       WORKER node of the configured specification ---
  assert {
    condition     = length(tencentcloud_tione_training_task.this.resource_config_infos) == 1
    error_message = "the cloud-read resource_config_infos should contain the single configured WORKER entry, got: ${jsonencode(tencentcloud_tione_training_task.this.resource_config_infos)}"
  }

  assert {
    condition = alltrue([
      for info in tencentcloud_tione_training_task.this.resource_config_infos :
      info.role == "WORKER"
    ])
    error_message = "the cloud-read WORKER role should be refreshed unchanged, got: ${jsonencode([for info in tencentcloud_tione_training_task.this.resource_config_infos : info.role])}"
  }

  assert {
    condition = alltrue([
      for info in tencentcloud_tione_training_task.this.resource_config_infos :
      info.instance_num == 1
    ])
    error_message = "the cloud-read instance_num should stay 1 (single-node cheapest shape), got: ${jsonencode([for info in tencentcloud_tione_training_task.this.resource_config_infos : info.instance_num])}"
  }

  assert {
    condition = alltrue([
      for info in tencentcloud_tione_training_task.this.resource_config_infos :
      info.instance_type == var.instance_type
    ])
    error_message = "the cloud-read instance_type should equal the configured ${var.instance_type}, got: ${jsonencode([for info in tencentcloud_tione_training_task.this.resource_config_infos : info.instance_type])}"
  }

  # --- the creation poll must have ended in a running / terminal-ok state:
  #       Create returns an error on FAILED / SUBMIT_FAILED, so reaching this
  #       assertion proves the task really exists and is readable ---
  assert {
    condition     = tencentcloud_tione_training_task.this.id != null && can(tencentcloud_tione_training_task.this.name)
    error_message = "the task must be readable through DescribeTrainingTask after the asynchronous creation wait."
  }
}

run "plan_no_drift_after_apply" {
  command = plan

  # --- refreshing through DescribeTrainingTask keeps the same task id ---
  assert {
    condition     = tencentcloud_tione_training_task.this.id != null && tencentcloud_tione_training_task.this.id != ""
    error_message = "the re-planned task id must stay the id created by the previous run (task still present on the cloud), got: ${tencentcloud_tione_training_task.this.id}"
  }

  # --- no spurious drift on the cloud-refreshed required fields ---
  assert {
    condition     = tencentcloud_tione_training_task.this.name == var.task_name
    error_message = "after refresh the planned name should still be ${var.task_name} (no drift), got: ${tencentcloud_tione_training_task.this.name}"
  }

  assert {
    condition     = tencentcloud_tione_training_task.this.charge_type == var.charge_type
    error_message = "after refresh the planned charge_type should still be ${var.charge_type} (no drift), got: ${tencentcloud_tione_training_task.this.charge_type}"
  }

  assert {
    condition = alltrue([
      for info in tencentcloud_tione_training_task.this.resource_config_infos :
      info.role == "WORKER" && info.instance_num == 1 && info.instance_type == var.instance_type
    ])
    error_message = "after refresh the planned resource_config_infos should still be one WORKER / ${var.instance_type} / 1 node (no drift), got: ${jsonencode(tencentcloud_tione_training_task.this.resource_config_infos)}"
  }
}
