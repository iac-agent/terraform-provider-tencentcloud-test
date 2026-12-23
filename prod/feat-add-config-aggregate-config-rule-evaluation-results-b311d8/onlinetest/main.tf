provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed suffix so nothing created by this test can ever collide with an
  # existing resource of the executing account.
  suffix = "-tfagentflow"

  prefix = "${var.name_prefix}${local.suffix}"

  # Creator UIN of the account group; falls back to the account OwnerUIN of the
  # execution credentials.
  owner_uin = coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)
}

data "tencentcloud_user_info" "this" {}

# ==============================================================================
# Online tests for the tencentcloud_config_aggregate_config_rule_evaluation_results
# data source (ListAggregateConfigRuleEvaluationResults, config v20220802).
#
# The data source is a pure read query: it lists evaluation results of one
# aggregate config rule under one account group (Required: account_group_id /
# config_rule_id, both from this test's own aggregator / aggregate rule) and
# writes them into `items`. It creates nothing itself.
#
# Everything referenced below is created by this very configuration and
# destroyed by `terraform test` at the end of the run:
#   - tencentcloud_config_aggregator.example  (account group, RD global type, free)
#   - tencentcloud_config_aggregate_config_rule.example (system preset rule under it, free)
#
# No existing cloud resource is referenced and no parameter value / credential
# is committed to the repo.
# ==============================================================================

# Account group (aggregator) used as the scope of the aggregate rule. Type RD
# (global aggregator) needs no member account list and is free.
resource "tencentcloud_config_aggregator" "example" {
  name        = "${local.prefix}-aggregator"
  description = "account group for the config aggregate evaluation results online test"
  type        = "RD"
  owner_uin   = local.owner_uin
}

# System preset aggregate rule under the account group above. Its rule_id is the
# Required config_rule_id of the data source under test (no hard-coded id).
resource "tencentcloud_config_aggregate_config_rule" "example" {
  account_group_id = tencentcloud_config_aggregator.example.account_group_id
  identifier       = var.rule_identifier
  identifier_type  = "SYSTEM"
  rule_name        = "${local.prefix}-rule"
  resource_type    = [var.rule_resource_type]
  risk_level       = var.risk_level
  description      = "aggregate rule for the config aggregate evaluation results online test"

  trigger_type = [
    {
      message_type                = "ScheduledNotification"
      maximum_execution_frequency = "TwentyFour_Hours"
    },
  ]
}

locals {
  account_group_id = tencentcloud_config_aggregator.example.account_group_id
  config_rule_id   = tencentcloud_config_aggregate_config_rule.example.rule_id

  # Representative values sampled from the real (unfiltered) result so the
  # filtered queries below are driven by real cloud data instead of any
  # hard-coded parameter value. When the rule has no evaluation result yet, a
  # non-matching placeholder is used and the value-dependent asserts are
  # skipped (an empty list is a valid response, not a failure).
  all_items = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items

  sample_resource_type = try([for i in local.all_items : i.resource_type if i.resource_type != null && i.resource_type != ""][0], "")
  sample_compliance    = try([for i in local.all_items : i.compliance_type if i.compliance_type != null && i.compliance_type != ""][0], "")
  sample_owner_id      = try([for i in local.all_items : i.resource_owner_id if i.resource_owner_id != null][0], 0)

  has_sample_resource_type = local.sample_resource_type != ""
  has_sample_compliance    = local.sample_compliance != ""
  has_sample_owner_id      = local.sample_owner_id != 0

  filter_resource_type = local.has_sample_resource_type ? local.sample_resource_type : var.nonexist_resource_type
  filter_compliance    = local.has_sample_compliance ? local.sample_compliance : var.compliance_types[0]
  filter_owner_id      = local.has_sample_owner_id ? local.sample_owner_id : var.nonexist_owner_id
}

# Case 1 - minimal query: only the two Required arguments, every Optional filter
# omitted.
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "all" {
  account_group_id = local.account_group_id
  config_rule_id   = local.config_rule_id
}

# Case 2 - filter by resource_type (documented list(string) filter).
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "by_resource_type" {
  account_group_id = local.account_group_id
  config_rule_id   = local.config_rule_id
  resource_type    = [local.filter_resource_type]
}

# Case 3 - filter by compliance_type (COMPLIANT / NON_COMPLIANT).
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "by_compliance_type" {
  account_group_id = local.account_group_id
  config_rule_id   = local.config_rule_id
  compliance_type  = [local.filter_compliance]
}

# Case 4 - filter by resource_owner_id (resource owner UIN).
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "by_resource_owner_id" {
  account_group_id  = local.account_group_id
  config_rule_id    = local.config_rule_id
  resource_owner_id = local.filter_owner_id
}

# Case 5 - filter by resource_owner_ids (list of owner UINs).
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "by_resource_owner_ids" {
  account_group_id   = local.account_group_id
  config_rule_id     = local.config_rule_id
  resource_owner_ids = [local.filter_owner_id]
}

# Case 6 - all Optional filters combined.
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "by_all_filters" {
  account_group_id   = local.account_group_id
  config_rule_id     = local.config_rule_id
  resource_type      = [local.filter_resource_type]
  compliance_type    = [local.filter_compliance]
  resource_owner_id  = local.filter_owner_id
  resource_owner_ids = [local.filter_owner_id]
}

output "account_group_id" {
  description = "Account group id created by this test."
  value       = local.account_group_id
}

output "config_rule_id" {
  description = "Aggregate config rule id created by this test."
  value       = local.config_rule_id
}

output "all_datasource_id" {
  description = "Random token id of the minimal (unfiltered) query."
  value       = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id
}

output "all_items_count" {
  description = "Number of evaluation results returned by the unfiltered query (0 is valid)."
  value       = length(local.all_items)
}

output "filter_resource_type" {
  value = local.filter_resource_type
}

output "filter_compliance" {
  value = local.filter_compliance
}

output "filter_owner_id" {
  value = local.filter_owner_id
}

output "has_sample_resource_type" {
  value = local.has_sample_resource_type
}

output "has_sample_compliance" {
  value = local.has_sample_compliance
}

output "has_sample_owner_id" {
  value = local.has_sample_owner_id
}
