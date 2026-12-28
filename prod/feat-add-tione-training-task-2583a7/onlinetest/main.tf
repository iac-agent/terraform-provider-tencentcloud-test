provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_training_task
# (CreateTrainingTask + DescribeTrainingTask poll + DeleteTrainingTask,
#  TI-ONE v20211111. The cloud has no update API: every configurable
#  attribute is RequiresReplace, so this online test only covers the
#  Create/Read paths; the destroy phase of `terraform test` exercises
#  DeleteTrainingTask.)
#
# Cost / network shape (hard requirements):
#   * exactly ONE billed resource (the training task itself), smallest
#     documented postpaid specification TI.S.LARGE.POST (4C8G), 1 node,
#     charge_type POSTPAID_BY_HOUR (no yearly/monthly subscription);
#   * no public exposure of any kind (expose_network_config left unset,
#     no EIP / public CLB / 0.0.0.0/0 ingress anywhere);
#   * no dependency on pre-existing account resources (no default VPC /
#     subnet / COS bucket referenced, vpc_id / subnet_id / code_package_path
#     / output / data_configs all omitted), so dependencyFields is empty;
#   * `terraform test` destroys the task at the end of the run, leaving no
#     residue.
# ---------------------------------------------------------------------------

resource "tencentcloud_tione_training_task" "this" {
  name        = var.task_name
  charge_type = var.charge_type

  # Cheapest postpaid shape: a single WORKER node of the smallest documented
  # specification.
  resource_config_infos = [
    {
      role          = "WORKER"
      instance_type = var.instance_type
      instance_num  = 1
    },
  ]

  # Minimal legal startup command: a no-op echo that finishes immediately,
  # keeping the pay-as-you-go billing window as short as possible.
  start_cmd_info = {
    start_cmd = var.start_cmd
  }

  # The asynchronous creation may legitimately take a while to schedule.
  timeouts {
    create = "60m"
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
  }
}

output "training_task_id" {
  value = tencentcloud_tione_training_task.this.id
}
