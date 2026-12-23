# Mock tests for tencentcloud_config_aggregate_config_rule_resource_evaluation_results
# (ListAggregateConfigRuleResourceEvaluationResults, config v20220802).
#
# Schema attributes per the authoritative resource data:
#   account_group_id string        Optional  (AccountGroupId)
#   id               string        Computed  (random token, BuildToken())
#   items            list(object)  Computed  (nested resource_tags + annotation)
#
# override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (tuple vs object type mismatch), so items is not mocked
# explicitly; plan-phase schema checks exercise the input schema and apply
# verifies the configuration is accepted and outputs/references resolve.

override_data {
  target = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal
  values = {
    id               = "mock-aggregate-rule-eval-minimal"
    account_group_id = "ca-mock0001"
  }
}

override_data {
  target = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.empty
  values = {
    id = "mock-aggregate-rule-eval-empty"
  }
}

# Plan-phase schema check: Optional account_group_id omitted must pass plan.
run "plan_omitted_account_group_id" {
  command = plan

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.empty.account_group_id == null
    error_message = "Optional account_group_id should default to null when omitted"
  }
}

# Plan-phase schema check: Optional account_group_id configured.
run "plan_account_group_id" {
  command = plan

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.account_group_id == "ca-mock0001"
    error_message = "Optional account_group_id should be accepted by the schema and kept in plan"
  }
}

# Apply with override: configuration accepted, mocked id resolves through
# outputs and references resolve.
run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.id == "mock-aggregate-rule-eval-minimal" && data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.id != "" && output.minimal_id == "mock-aggregate-rule-eval-minimal"
    error_message = "mocked data source id should resolve through the output"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.minimal.account_group_id == "ca-mock0001" && output.minimal_account_group_id == "ca-mock0001"
    error_message = "account_group_id should keep its configured value in state and resolve through the output"
  }
}

run "apply_empty_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.empty.id == "mock-aggregate-rule-eval-empty"
    error_message = "data source with all Optional arguments omitted should apply with mocked id"
  }
}
