provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_csip_scan_task is a Framework managed resource (GENERAL): the
# one-time immediate scan task created by CreateScanTask (CSIP v20221121)
# whose resource id is the returned TaskID. Every configurable attribute is
# RequiresReplace (no update API exists) and Delete is a state-only no-op
# (no delete API exists; the task is a one-time execution record that reaches
# a terminal state by itself), so destroying only removes the resource from
# the Terraform state.
#
# member_id is intentionally not set: it only applies to organization (group)
# master accounts and has no auto-generatable valid value for a standalone
# account. See variables.tf.

resource "tencentcloud_csip_scan_task" "example" {
  task_mode    = var.task_mode
  rule_ids     = var.rule_ids
  standard_ids = var.standard_ids
}

output "scan_task_id" {
  value = tencentcloud_csip_scan_task.example.id
}
