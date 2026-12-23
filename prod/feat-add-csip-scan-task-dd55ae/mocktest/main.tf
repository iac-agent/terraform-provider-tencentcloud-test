provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: every optional attribute of tencentcloud_csip_scan_task
# (member_id / task_mode / rule_ids / standard_ids, all RequiresReplace).
resource "tencentcloud_csip_scan_task" "full" {
  member_id    = ["member-mock-1001", "member-mock-1002"]
  task_mode    = 1
  rule_ids     = ["rule-mock-0001", "rule-mock-0002"]
  standard_ids = [1001, 1002]
}

# Minimal configuration: all attributes are Optional, so an empty block must
# be accepted by the provider schema.
resource "tencentcloud_csip_scan_task" "minimal" {
}

output "scan_task_id" {
  value = tencentcloud_csip_scan_task.full.id
}
