provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_config_aggregate_config_rule_resource_evaluation_results
# (ListAggregateConfigRuleResourceEvaluationResults, config v20220802).
# Schema per the authoritative resource data:
#   account_group_id  string         Optional  (AccountGroupId)
#   id                string         Computed  (random token, BuildToken())
#   items             list(object)   Computed  (Items: rule_id, rule_name,
#                                     rule_identifier, rule_description,
#                                     rule_owner_id, rule_risk_level,
#                                     resource_id, resource_type, resource_name,
#                                     resource_region, resource_tags list(object
#                                     tag_key/tag_value), annotation object
#                                     configuration/desired_value/operator/property)
# Mock tests never reach the real cloud API.

# Minimal query: only the single Optional argument.
data "tencentcloud_config_aggregate_config_rule_resource_evaluation_results" "minimal" {
  account_group_id = "ca-mock0001"
}

# Query with all Optional arguments omitted.
data "tencentcloud_config_aggregate_config_rule_resource_evaluation_results" "empty" {
}

output "minimal_id" {
  value = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.id
}

output "minimal_account_group_id" {
  value = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.account_group_id
}

output "minimal_items" {
  value = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.items
}
