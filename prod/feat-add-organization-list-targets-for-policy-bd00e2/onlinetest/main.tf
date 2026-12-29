provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed unique suffix (last 6 chars of the task id) so nothing created by
  # this test can ever collide with existing resources in the account.
  name_prefix = "${var.policy_name_prefix}-tfagentflow"

  # Dependency resource: an existing policy id filled in the "01 执行前置"
  # step wins, otherwise the dedicated service control policy self-created
  # below is used.
  use_self_policy = trimspace(var.policy_id) == ""

  policy_id = local.use_self_policy ? tonumber(tencentcloud_organization_org_manage_policy.this[0].policy_id) : tonumber(trimspace(var.policy_id))
}

# ==============================================================================
# Online tests for the tencentcloud_organization_list_targets_for_policy data
# source (ListTargetsForPolicy, organization v20210331).
#
# The data source is a pure read query: it lists the targets associated with a
# policy (uin / related_type / name / add_time), writing `list` into state;
# the state id is a random token generated at read time. It creates nothing
# itself.
#
# Dependency created here and destroyed by `terraform test` at the end of the
# run: tencentcloud_organization_org_manage_policy.this (a service control
# policy, free of charge, with no target attached). No existing cloud resource
# is referenced and no parameter value / credential is committed to the repo.
# ==============================================================================

# Dependency: the service control policy whose associated targets are queried.
# Free of charge. Skipped (count = 0) when an existing policy_id is supplied.
resource "tencentcloud_organization_org_manage_policy" "this" {
  count = local.use_self_policy ? 1 : 0

  name        = local.name_prefix
  content     = var.policy_content
  type        = "SERVICE_CONTROL_POLICY"
  description = var.policy_description
}

# Case 1 - minimal query: only the Required policy_id argument is set.
data "tencentcloud_organization_list_targets_for_policy" "minimal" {
  policy_id = local.policy_id
}

# Case 2 - repeated read of the same minimal query (result stability).
data "tencentcloud_organization_list_targets_for_policy" "minimal_again" {
  policy_id = local.policy_id
}

# Case 3 - query with every documented Optional filter argument set.
data "tencentcloud_organization_list_targets_for_policy" "full" {
  policy_id   = local.policy_id
  target_type = "All"
  policy_type = var.policy_type
}

# Case 4 - keyword filter with a placeholder that matches no target.
data "tencentcloud_organization_list_targets_for_policy" "keyword_filter" {
  policy_id = local.policy_id
  keyword   = var.keyword_no_match
}

output "policy_id" {
  description = "Policy id used by the query (self-created or supplied)."
  value       = local.policy_id
}

output "use_self_policy" {
  description = "True when the test created its own dedicated policy (no existing policy_id supplied)."
  value       = local.use_self_policy
}

output "minimal_id" {
  description = "Random token id of the minimal query data source."
  value       = data.tencentcloud_organization_list_targets_for_policy.minimal.id
}

output "minimal_list" {
  description = "Targets returned by the minimal query."
  value       = data.tencentcloud_organization_list_targets_for_policy.minimal.list
}
