provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_l7_acc_rules_1216_01 (teo v2022-09-01,
# framework stack, data source only: the single Read calls DescribeL7AccRules
# with ZoneId / Filters (rule-id) / Limit / Offset and maps TotalCount + Rules
# ({ status, rule_id, rule_name, description[], custom_variables[],
# custom_variable_operations[], branches[], rule_priority }) into state; `id`
# is a random token generated at read time (resource_id =
# fwHelper.BuildToken()).
#
# The data source is read-only, so nothing is created remotely: it only queries
# the L7 acceleration rules of an existing EdgeOne site (zone_id) owned by the
# execution credentials. The site and its rules are never modified, deletion
# protection is not involved and `terraform test` has nothing to destroy, so
# the case leaves no residue behind and references no pre-existing cloud object
# by hard-coded ID.
# ==============================================================================

# Unfiltered query: only the Required zone_id is set, i.e. "return every L7
# acceleration rule of this site".
data "tencentcloud_teo_l7_acc_rules_1216_01" "all" {
  zone_id = var.zone_id
}

# Filtered query: the optional nested filters list(object{name, values}) with
# the documented `rule-id` filter.
data "tencentcloud_teo_l7_acc_rules_1216_01" "by_rule_id" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "rule-id"
      values = [var.rule_id_filter]
    },
  ]
}

locals {
  all_rules        = data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules
  filtered_rules   = data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules
  all_rule_ids     = [for r in local.all_rules : r.rule_id]
  filtered_rule_ids = [for r in local.filtered_rules : r.rule_id]

  # Documented rule status enumeration of DescribeL7AccRules.
  statuses = ["enable", "disable"]
}

output "all_rule_ids" {
  value = local.all_rule_ids
}

output "all_rules_count" {
  value = length(local.all_rules)
}

output "filtered_rule_ids" {
  value = local.filtered_rule_ids
}

output "all_datasource_id" {
  value = data.tencentcloud_teo_l7_acc_rules_1216_01.all.id
}

output "by_rule_id_datasource_id" {
  value = data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.id
}
