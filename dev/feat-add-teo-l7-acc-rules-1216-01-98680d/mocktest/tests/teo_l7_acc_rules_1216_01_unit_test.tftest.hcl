# Mock tests for the tencentcloud_teo_l7_acc_rules_1216_01 data source
# (DescribeL7AccRules, TEO v2022-09-01).
#
# override_data replaces the data source result so the provider Read never
# calls the cloud API. The value of a mock test is the schema layer (plan
# validates the configuration against the provider schema) plus resolution of
# the computed attributes / outputs.
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected object
# type, found tuple"), so the Computed `rules` list is not mocked and stays the
# empty list from mock state; only the scalar computed `id` is mocked.

override_data {
  target = data.tencentcloud_teo_l7_acc_rules_1216_01.minimal
  values = {
    id      = "mock-teo-l7-acc-rules-minimal"
    zone_id = "zone-mock0001"
  }
}

override_data {
  target = data.tencentcloud_teo_l7_acc_rules_1216_01.filtered
  values = {
    id      = "mock-teo-l7-acc-rules-filtered"
    zone_id = "zone-mock0001"
  }
}

run "plan_minimal_zone_id" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.minimal.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value during plan"
  }

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.minimal.filters == null
    error_message = "omitted Optional filters must stay null"
  }
}

run "plan_with_optional_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value during plan"
  }

  assert {
    condition     = length(data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.filters) == 1 && data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.filters[0].name == "rule-id" && tolist(data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.filters[0].values) == tolist(["rule-mock0001"])
    error_message = "filters should keep the configured nested name/values during plan"
  }
}

run "apply_minimal_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.minimal.id == "mock-teo-l7-acc-rules-minimal"
    error_message = "id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.minimal.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value"
  }

  assert {
    condition     = output.minimal_rules_count == 0
    error_message = "rules output should resolve to an empty list when no rules are returned"
  }
}

run "apply_filtered_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.id == "mock-teo-l7-acc-rules-filtered"
    error_message = "id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.filters[0].name == "rule-id" && tolist(data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.filters[0].values) == tolist(["rule-mock0001"])
    error_message = "filters should keep the configured nested conditions"
  }

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.rules != null && length(data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.rules) == 0
    error_message = "rules should be a known empty list"
  }

  assert {
    condition     = length(output.filtered_rule_ids) == 0 && output.filtered_first_rule_name == ""
    error_message = "outputs derived from rules should resolve when rules is empty"
  }
}

run "plan_minimal_rules_empty" {
  command = plan

  assert {
    condition     = output.minimal_rules_count == 0
    error_message = "output pending computation should resolve to 0 rules on plan"
  }
}
