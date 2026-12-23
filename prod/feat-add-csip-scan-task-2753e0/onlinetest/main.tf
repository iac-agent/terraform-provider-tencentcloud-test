provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_csip_scan_task is a Framework action: a one-time immediate scan
# task creation (CreateScanTask, CSIP 2022-11-21). An action holds no state
# and exposes no referenceable attributes (TaskID is not exposed), so the
# online verification is the apply itself: the real cloud call must return
# success, otherwise the action_trigger's on_failure = halt fails the run.
#
# The action creates no persistent managed cloud resource: the only object
# applied is the local terraform_data trigger, which `terraform test` destroys
# afterwards, leaving no residue behind.
#
# member_id is intentionally not set: it only applies to organization (group)
# master accounts and has no auto-generatable valid value for a standalone
# account. See variables.tf.

action "tencentcloud_csip_scan_task" "scan" {
  config {
    task_mode    = var.task_mode
    rule_ids     = var.rule_ids
    standard_ids = var.standard_ids
  }
}

# Built-in trigger resource: creating it invokes the action above.
resource "terraform_data" "scan" {
  input = "create csip immediate scan task"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_scan_task.scan]
      on_failure = halt
    }
  }
}
