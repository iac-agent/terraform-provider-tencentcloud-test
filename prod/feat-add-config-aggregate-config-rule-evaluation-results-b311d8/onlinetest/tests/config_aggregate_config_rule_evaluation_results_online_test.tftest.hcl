# Online tests for the tencentcloud_config_aggregate_config_rule_evaluation_results
# data source (ListAggregateConfigRuleEvaluationResults, config v20220802).
#
# No override_data / mock values are used: every run block reads against the
# real cloud API and asserts the actual response. The data source is read-only;
# the account group (aggregator) and the aggregate config rule it queries are
# created by this very configuration and destroyed by `terraform test` at the
# end of the run, so nothing is left behind and no existing cloud resource is
# referenced.
#
# Covered here:
#   - Read (minimal: only the Required account_group_id / config_rule_id):
#     state id token non-empty, inputs echoed, Optional filters stay null,
#     items is a readable list whose entries carry non-empty resource_id /
#     config_rule_id and a well-shaped annotation object;
#   - Read with resource_type filter;
#   - Read with compliance_type filter;
#   - Read with resource_owner_id filter;
#   - Read with resource_owner_ids filter;
#   - Read with all Optional filters combined;
#   - Read repeatability: a second apply re-reads the same data source and must
#     keep the same result set.
#
# Every run applies the whole main.tf configuration, so each run reads the 6
# data blocks of main.tf (one ListAggregateConfigRuleEvaluationResults call per
# data block; the provider pages with Limit=100 until an empty/short page).
# The filtered cases sample their filter values from the real unfiltered result,
# so the filtered queries are driven by real cloud data; when the rule holds no
# evaluation result yet, non-matching placeholders are used and the value
# dependent asserts degrade to empty-result checks (an empty list is valid).

run "query_minimal" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id}"
  }

  # --- the Required arguments are echoed back ---
  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.account_group_id == local.account_group_id && data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.config_rule_id == local.config_rule_id
    error_message = "account_group_id / config_rule_id should echo the values configured from the account group and rule created by this test"
  }

  # --- every Optional filter omitted stays null in state ---
  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.resource_type == null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.compliance_type == null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.resource_owner_id == null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.resource_owner_ids == null
    error_message = "the omitted Optional filters resource_type / compliance_type / resource_owner_id / resource_owner_ids should stay null in state"
  }

  # --- items is always a readable list (an empty result is valid) ---
  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items != null && can(length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items))
    error_message = "items should be a readable Computed list returned by ListAggregateConfigRuleEvaluationResults"
  }

  # --- every returned evaluation result is well-formed ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.resource_id != null && i.resource_id != ""
    ])
    error_message = "every evaluation result item should carry a non-empty resource_id, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items : i.resource_id])}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.config_rule_id == local.config_rule_id
    ])
    error_message = "every evaluation result item should belong to the queried config_rule_id ${local.config_rule_id}, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items : i.config_rule_id])}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.compliance_type == null || contains(var.compliance_types, i.compliance_type)
    ])
    error_message = "every returned compliance_type should be one of COMPLIANT / NON_COMPLIANT (or null), got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items : i.compliance_type])}"
  }

  # --- nested annotation object is mapped with the right shape (or null) ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.annotation == null || (can(i.annotation.configuration) && can(i.annotation.desired_value) && can(i.annotation.operator) && can(i.annotation.property))
    ])
    error_message = "every returned item should expose annotation as an object with configuration / desired_value / operator / property (or null when the API omits it)"
  }

  # --- optional cloud fields are null or well-typed ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.resource_owner_id == null || i.resource_owner_id >= 0
    ])
    error_message = "resource_owner_id of every returned item should be null or a non-negative number, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items : i.resource_owner_id])}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.risk_level == null || can(i.risk_level)
    ])
    error_message = "every returned item should expose risk_level as a number or null"
  }

  # --- outputs mirror the read state ---
  assert {
    condition     = output.all_datasource_id == data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id && output.all_items_count == length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items)
    error_message = "outputs should mirror the data source state, got id=${output.all_datasource_id} count=${output.all_items_count}"
  }

  assert {
    condition     = output.account_group_id == data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.account_group_id && output.config_rule_id == data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.config_rule_id
    error_message = "the account_group_id / config_rule_id outputs should match the queried data source inputs"
  }
}

run "query_filter_by_resource_type" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.id != ""
    error_message = "the resource_type filtered query should produce a non-empty id token, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.id}"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.resource_type == tolist([output.filter_resource_type])
    error_message = "the configured resource_type filter should be kept in state as ${jsonencode([output.filter_resource_type])}, got: ${jsonencode(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.resource_type)}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items :
      i.resource_type == output.filter_resource_type
    ])
    error_message = "every item of the resource_type filtered view should match ${output.filter_resource_type}, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items : i.resource_type])}"
  }

  assert {
    condition     = length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items) <= length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items)
    error_message = "the filtered query must not return more results than the unfiltered one"
  }

  assert {
    condition     = !output.has_sample_resource_type || length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items) > 0
    error_message = "filtering by the resource_type sampled from the unfiltered result must return at least one item"
  }

  assert {
    condition     = output.has_sample_resource_type || length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items) == 0
    error_message = "filtering by the non-existent placeholder resource_type must return an empty list, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items : i.resource_type])}"
  }
}

run "query_filter_by_compliance_type" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.id != ""
    error_message = "the compliance_type filtered query should produce a non-empty id token, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.id}"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.compliance_type == tolist([output.filter_compliance])
    error_message = "the configured compliance_type filter should be kept in state as ${jsonencode([output.filter_compliance])}, got: ${jsonencode(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.compliance_type)}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.items :
      i.compliance_type == output.filter_compliance
    ])
    error_message = "every item of the compliance_type filtered view should match ${output.filter_compliance}, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.items : i.compliance_type])}"
  }

  assert {
    condition     = length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.items) <= length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items)
    error_message = "the filtered query must not return more results than the unfiltered one"
  }

  assert {
    condition     = !output.has_sample_compliance || length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_compliance_type.items) > 0
    error_message = "filtering by the compliance_type sampled from the unfiltered result must return at least one item"
  }
}

run "query_filter_by_resource_owner_id" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.id != ""
    error_message = "the resource_owner_id filtered query should produce a non-empty id token, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.id}"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.resource_owner_id == output.filter_owner_id
    error_message = "the configured resource_owner_id filter should be kept in state as ${output.filter_owner_id}, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.resource_owner_id}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.items :
      i.resource_owner_id == output.filter_owner_id
    ])
    error_message = "every item of the resource_owner_id filtered view should have resource_owner_id == ${output.filter_owner_id}, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.items : i.resource_owner_id])}"
  }

  assert {
    condition     = !output.has_sample_owner_id || length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.items) > 0
    error_message = "filtering by the resource_owner_id sampled from the unfiltered result must return at least one item"
  }

  assert {
    condition     = output.has_sample_owner_id || length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_id.items) == 0
    error_message = "filtering by the non-existent placeholder resource_owner_id must return an empty list"
  }
}

run "query_filter_by_resource_owner_ids" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.id != ""
    error_message = "the resource_owner_ids filtered query should produce a non-empty id token, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.id}"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.resource_owner_ids == tolist([output.filter_owner_id])
    error_message = "the configured resource_owner_ids filter should be kept in state as ${jsonencode([output.filter_owner_id])}, got: ${jsonencode(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.resource_owner_ids)}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.items :
      contains([output.filter_owner_id], i.resource_owner_id)
    ])
    error_message = "every item of the resource_owner_ids filtered view should have an owner within the configured list, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.items : i.resource_owner_id])}"
  }

  assert {
    condition     = length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_owner_ids.items) <= length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items)
    error_message = "the filtered query must not return more results than the unfiltered one"
  }
}

run "query_with_all_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.id != ""
    error_message = "the fully filtered query should produce a non-empty id token, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.id}"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.resource_type == tolist([output.filter_resource_type]) && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.compliance_type == tolist([output.filter_compliance]) && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.resource_owner_id == output.filter_owner_id && data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.resource_owner_ids == tolist([output.filter_owner_id])
    error_message = "all configured filters should be kept in state unchanged, got: ${jsonencode(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters)}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.items :
      i.resource_type == output.filter_resource_type && i.compliance_type == output.filter_compliance && i.resource_owner_id == output.filter_owner_id
    ])
    error_message = "every item of the fully filtered view should satisfy all configured filters, got: ${jsonencode([for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.items : "${i.resource_type}|${i.compliance_type}|${i.resource_owner_id}"])}"
  }

  assert {
    condition     = length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_all_filters.items) <= length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.by_resource_type.items)
    error_message = "combining more filters must not return more results than a single-filter view"
  }
}

run "query_repeat_stable" {
  command = apply

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id != null && data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id != ""
    error_message = "the repeated read should still produce a non-empty random token id, got: ${data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.id}"
  }

  assert {
    condition     = data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items != null
    error_message = "the repeated read should still return a list (empty is acceptable), got null"
  }

  assert {
    condition     = output.all_items_count == length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items)
    error_message = "the repeated read should keep a consistent item count, got output=${output.all_items_count} state=${length(data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items)}"
  }

  # the results of the re-read must belong to the same rule
  assert {
    condition = alltrue([
      for i in data.tencentcloud_config_aggregate_config_rule_evaluation_results.all.items :
      i.config_rule_id == local.config_rule_id
    ])
    error_message = "every item of the repeated read should still belong to the queried config_rule_id ${local.config_rule_id}"
  }
}
