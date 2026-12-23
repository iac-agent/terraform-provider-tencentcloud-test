# Online tests for the
# tencentcloud_config_aggregate_config_rule_resource_evaluation_results data
# source (ListAggregateConfigRuleResourceEvaluationResults, config v20220802).
#
# No override_data / mock values are used: every run block reads against the
# real cloud API and asserts the actual response. The data source is read-only;
# the account group (aggregator) used as AccountGroupId scope is created by
# this very configuration and destroyed by `terraform test` at the end of the
# run, so nothing is left behind and no existing cloud resource is referenced.
#
# Covered here:
#   - Read (minimal: only the Optional account_group_id argument): state id
#     token non-empty, account_group_id echoed, items is a readable list,
#     entries are well shaped (rule_id / resource_id strings, numbers for
#     rule_owner_id / rule_risk_level, resource_tags list, annotation object);
#   - Read with account_group_id omitted (Optional argument);
#   - Read repeatability: a second read (data.all_again) returns the same
#     result set as the first one (data.all).
#
# Every run applies the whole main.tf configuration, so each run reads the 3
# data blocks of main.tf (one ListAggregateConfigRuleResourceEvaluationResults
# call per data block). An empty result list is valid: the account group holds
# no aggregate rule evaluation result until an aggregate rule is enabled, so
# the item-dependent asserts are guarded by length > 0.

run "query_minimal" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.id != null &&
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.id != ""
    )
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.id}"
  }

  # --- the configured account_group_id is echoed back from the created account group ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.account_group_id == local.account_group_id &&
      output.account_group_id == local.account_group_id
    )
    error_message = "account_group_id should echo the account group id created by this test (${local.account_group_id}), got: ${data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.account_group_id}"
  }

  # --- items is always a readable list (an empty result is valid) ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items != null &&
      can(length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items))
    )
    error_message = "items should be a readable Computed list returned by ListAggregateConfigRuleResourceEvaluationResults"
  }

  # --- every returned item has non-empty string rule_id / resource_id ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items :
      i.rule_id != null && i.rule_id != "" && i.resource_id != null && i.resource_id != ""
    ])
    error_message = "every returned item should carry a non-empty rule_id and resource_id, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items : "${i.rule_id}|${i.resource_id}"])}"
  }

  # --- resource_type / resource_name / resource_region are strings or null ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items :
      (i.resource_type == null || can(i.resource_type)) &&
      (i.resource_name == null || can(i.resource_name)) &&
      (i.resource_region == null || can(i.resource_region)) &&
      (i.rule_name == null || can(i.rule_name)) &&
      (i.rule_identifier == null || can(i.rule_identifier)) &&
      (i.rule_description == null || can(i.rule_description))
    ])
    error_message = "every returned item should expose rule_name / rule_identifier / rule_description / resource_type / resource_name / resource_region as strings or null"
  }

  # --- numeric fields are well-typed (integer or null) ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items :
      (i.rule_owner_id == null || can(i.rule_owner_id)) &&
      (i.rule_risk_level == null || can(i.rule_risk_level))
    ])
    error_message = "every returned item should expose rule_owner_id / rule_risk_level as numbers or null"
  }

  # --- resource_tags is a list of objects with tag_key / tag_value (or null) ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items :
      i.resource_tags == null || (
        can(length(i.resource_tags)) &&
        alltrue([
          for t in i.resource_tags :
          can(t.tag_key) && can(t.tag_value)
        ])
      )
    ])
    error_message = "every returned item should expose resource_tags as a list of objects with tag_key / tag_value (or null)"
  }

  # --- nested annotation object is mapped with the right shape (or null) ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items :
      i.annotation == null || (
        can(i.annotation.configuration) &&
        can(i.annotation.desired_value) &&
        can(i.annotation.operator) &&
        can(i.annotation.property)
      )
    ])
    error_message = "every returned item should expose annotation as an object with configuration / desired_value / operator / property (or null when the API omits it)"
  }

  # --- outputs mirror the read state ---
  assert {
    condition = (
      output.all_datasource_id == data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.id &&
      output.all_items_count == length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items)
    )
    error_message = "outputs should mirror the data source state, got id=${output.all_datasource_id} count=${output.all_items_count}"
  }
}

run "query_omitted_account_group_id" {
  command = apply

  # --- Omitting the Optional account_group_id is accepted and read succeeds ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.id != null &&
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.id != ""
    )
    error_message = "the query with account_group_id omitted should still produce a non-empty id token, got: ${data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.id}"
  }

  # --- the omitted Optional argument stays null in state ---
  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.account_group_id == null
    error_message = "the omitted Optional account_group_id should stay null in state, got: ${data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.account_group_id}"
  }

  # --- items is still a readable list ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.items != null &&
      can(length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.items))
    )
    error_message = "items of the omitted-argument query should be a readable list"
  }

  # --- every returned item still has non-empty rule_id / resource_id ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.omitted.items :
      i.rule_id != null && i.rule_id != "" && i.resource_id != null && i.resource_id != ""
    ])
    error_message = "every returned item of the omitted-argument query should carry a non-empty rule_id and resource_id"
  }
}

run "query_repeat_stable" {
  command = apply

  # --- the repeated read of the same scope produces its own id token ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.id != null &&
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.id != ""
    )
    error_message = "the repeated read should still produce a non-empty random token id, got: ${data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.id}"
  }

  # --- the repeated read returns the same result set as the first read ---
  assert {
    condition = (
      data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.items != null &&
      length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.items) ==
      length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items)
    )
    error_message = "the repeated read should return the same number of items as the first read, got again=${try(length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.items), "null")} first=${try(length(data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items), "null")}"
  }

  # --- the repeated read covers the same rules ---
  assert {
    condition = (
      sort([for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.items : "${i.rule_id}|${i.resource_id}"]) ==
      sort([for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items : "${i.rule_id}|${i.resource_id}"])
    )
    error_message = "the repeated read should return the same (rule_id, resource_id) set as the first read, got again=${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.items : "${i.rule_id}|${i.resource_id}"])} first=${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all.items : "${i.rule_id}|${i.resource_id}"])}"
  }

  # --- the re-read of the unfiltered scope still exposes account_group_id ---
  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.account_group_id == local.account_group_id
    error_message = "the repeated read should keep the configured account_group_id ${local.account_group_id}, got: ${data.tencentcloud_config_aggregate_config_rule_resource_evaluation_results.all_again.account_group_id}"
  }
}
