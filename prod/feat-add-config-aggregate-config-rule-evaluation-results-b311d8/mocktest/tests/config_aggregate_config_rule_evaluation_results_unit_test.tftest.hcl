# Mock tests for the tencentcloud_config_aggregate_config_rule_evaluation_results
# data source (ListAggregateConfigRuleEvaluationResults, config v20220802).
#
# Schema attributes per the authoritative resource data:
#   account_group_id   string        Required  (AccountGroupId)
#   config_rule_id     string        Required  (ConfigRuleId)
#   resource_type      list(string)  Optional  (ResourceType)
#   compliance_type    list(string)  Optional  (ComplianceType)
#   resource_owner_id  number        Optional  (ResourceOwnerId)
#   resource_owner_ids list(number)  Optional  (ResourceOwnerIds)
#   id                 string        Computed  (random token, BuildToken())
#   items              list(object)  Computed  (evaluation results, nested
#                                    annotation object)
#
# override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (tuple vs object type mismatch), so items is not mocked
# explicitly; plan-phase schema checks exercise the whole input schema and
# apply verifies the configuration is accepted and outputs/references resolve.

override_data {
  target = data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal
  values = {
    id               = "mock-aggregate-eval-minimal"
    account_group_id = "ca-mock0001"
    config_rule_id   = "cr-mock0001"
  }
}

override_data {
  target = data.tencentcloud_config_aggregate_config_rule_evaluation_results.full
  values = {
    id               = "mock-aggregate-eval-full"
    account_group_id = "ca-mock0002"
    config_rule_id   = "cr-mock0002"
  }
}

# Plan-phase schema check: Optional filters omitted must pass plan.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.account_group_id == "ca-mock0001" && data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.config_rule_id == "cr-mock0001"
    error_message = "required arguments account_group_id / config_rule_id should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.resource_type == null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.compliance_type == null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.resource_owner_id == null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.resource_owner_ids == null
    error_message = "all Optional filter arguments should default to null when omitted"
  }
}

# Plan-phase schema check: all Optional filter arguments set.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.account_group_id == "ca-mock0002" && data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.config_rule_id == "cr-mock0002"
    error_message = "required arguments should be accepted for the full configuration"
  }

  assert {
    condition     = tolist(data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.resource_type) == tolist(["CVM"]) && tolist(data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.compliance_type) == tolist(["NON_COMPLIANT"])
    error_message = "optional list(string) filters resource_type / compliance_type should plan with configured values"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.resource_owner_id == 100000000001 && tolist(data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.resource_owner_ids) == tolist([100000000001, 100000000002])
    error_message = "optional numeric filters resource_owner_id / resource_owner_ids should plan with configured values"
  }
}

# Apply with override: configuration accepted, mocked id resolves through
# outputs and references resolve.
run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.id == "mock-aggregate-eval-minimal" && data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.id != "" && output.minimal_id == "mock-aggregate-eval-minimal"
    error_message = "mocked data source id should resolve through the output"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.account_group_id == "ca-mock0001" && data.tencentcloud_config_aggregate_config_rule_evaluation_results.minimal.config_rule_id == "cr-mock0001"
    error_message = "account_group_id / config_rule_id should keep configured values in state"
  }
}

run "apply_full_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.id == "mock-aggregate-eval-full" && output.full_id == "mock-aggregate-eval-full"
    error_message = "full configuration should apply and its mocked id should resolve through the output"
  }

  assert {
    condition     = tolist(data.tencentcloud_config_aggregate_config_rule_evaluation_results.full.compliance_type) == tolist(["NON_COMPLIANT"]) && tolist(output.full_compliance_type) == tolist(["NON_COMPLIANT"])
    error_message = "compliance_type should keep its configured value and resolve through the output"
  }
}
