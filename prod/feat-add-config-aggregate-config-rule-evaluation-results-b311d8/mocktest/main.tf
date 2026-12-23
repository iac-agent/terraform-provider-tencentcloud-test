provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_config_aggregate_config_rule_evaluation_results
# (ListAggregateConfigRuleEvaluationResults, config v20220802).
# Required arguments: account_group_id (string), config_rule_id (string).
# Optional arguments:
#   resource_type      list(string)
#   compliance_type    list(string)
#   resource_owner_id  number
#   resource_owner_ids list(number)
# Computed: id (random token) and items (list of evaluation result objects,
# each with a nested annotation object).
# Mock tests never reach the real cloud API.

# Minimal query: only the two Required arguments.
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "minimal" {
  account_group_id = "ca-mock0001"
  config_rule_id   = "cr-mock0001"
}

# Full query: every Optional filter set as well.
data "tencentcloud_config_aggregate_config_rule_evaluation_results" "full" {
  account_group_id   = "ca-mock0002"
  config_rule_id     = "cr-mock0002"
  resource_type      = ["CVM"]
  compliance_type    = ["NON_COMPLIANT"]
  resource_owner_id  = 100000000001
  resource_owner_ids = [100000000001, 100000000002]
}

output "minimal_id" {
  value = data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.id
}

output "full_id" {
  value = data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.id
}

output "full_compliance_type" {
  value = data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.compliance_type
}
