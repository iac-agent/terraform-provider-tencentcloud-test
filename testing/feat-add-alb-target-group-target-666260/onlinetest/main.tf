provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# The provider does not manage new-generation ALB target groups yet, so the
# target group and its backend service are injected as variables. This
# configuration only adds ONE target (backend service) to that target group;
# `terraform test` removes it again with RemoveTargetsFromTargetGroup at the end
# of the run, so nothing is left behind in the account and no pre-existing
# target of the group is touched.
resource "tencentcloud_alb_target_group_target" "example" {
  target_group_id = var.target_group_id
  target_ip       = var.target_ip
  port            = var.target_port

  # Explicit (non-default) weight so the read-back assertion proves the
  # configured value and not the API default of 10.
  weight = var.weight
}

# Exposed so a later run can prove that a refresh + re-apply keeps the same
# target instead of destroying and re-adding it.
output "target_id" {
  description = "State id of the target, formatted as target_group_id#target_id#port."
  value       = tencentcloud_alb_target_group_target.example.id
}
