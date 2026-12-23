provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

data "tencentcloud_user_info" "this" {}

locals {
  # Fixed suffix so nothing created by this test can ever collide with an
  # existing resource of the executing account.
  suffix = "-tfagentflow"

  name = "${var.name_prefix}${local.suffix}"

  # Creator UIN of the account group; falls back to the account OwnerUIN of the
  # execution credentials.
  owner_uin = coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)

  # Use the supplied dependency id when present, otherwise the self-created one.
  use_self_account_group = trimspace(coalesce(var.account_group_id, "")) == ""
}

# ==============================================================================
# Online tests for the
# tencentcloud_config_aggregate_config_rule_resource_evaluation_results data
# source (ListAggregateConfigRuleResourceEvaluationResults, config v20220802).
#
# The data source is a pure read query: it lists the resource evaluation results
# of an account group, writing `items` into state. The schema exposes only one
# Optional input (account_group_id); the state id is a random token generated
# at read time. It creates nothing itself.
#
# Everything referenced below is created by this very configuration and
# destroyed by `terraform test` at the end of the run:
#   - tencentcloud_config_aggregator.this (account group, RD global type, free)
#
# No existing cloud resource is referenced and no parameter value / credential
# is committed to the repo.
# ==============================================================================

# Dependency: account group (aggregator) used as the AccountGroupId scope of
# the query. Type RD (global aggregator) needs no member account list and is
# free. Skipped (count = 0) when an existing account_group_id is supplied.
resource "tencentcloud_config_aggregator" "this" {
  count = local.use_self_account_group ? 1 : 0

  name        = local.name
  description = "account group for the config aggregate rule resource evaluation results online test"
  type        = "RD"
  owner_uin   = local.owner_uin
}

locals {
  account_group_id = local.use_self_account_group ? one(tencentcloud_config_aggregator.this[*].account_group_id) : var.account_group_id
}

# Case 1 - minimal query: only the Optional account_group_id argument provided.
data "tencentcloud_config_aggregate_config_rule_resource_evaluation_results" "all" {
  account_group_id = local.account_group_id
}

# Case 2 - query with account_group_id omitted (Optional argument omitted).
data "tencentcloud_config_aggregate_config_rule_resource_evaluation_results" "omitted" {
}

# Case 3 - repeated read of the same query (stability of the result set).
data "tencentcloud_config_aggregate_config_rule_resource_evaluation_results" "all_again" {
  account_group_id = local.account_group_id
}

output "account_group_id" {
  description = "Account group id used by the query (self-created or supplied)."
  value       = local.account_group_id
}

output "all_datasource_id" {
  description = "Random token id of the minimal query."
  value       = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.id
}

output "all_items_count" {
  description = "Number of resource evaluation results returned (0 is valid)."
  value       = length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items)
}

output "all_items" {
  description = "Items returned by the minimal query."
  value       = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items
}
