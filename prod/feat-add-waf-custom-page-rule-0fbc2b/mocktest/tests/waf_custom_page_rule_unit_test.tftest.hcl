# Mock tests for the tencentcloud_waf_custom_page_rule data source
# (DescribeCustomPageRule, waf v20180125).
#
# Schema attributes per the authoritative resource data:
#   page_id   string Required           (custom page ID)
#   filters   list of objects Optional (each: name string Required,
#                                        values list(string) Required,
#                                        exact_match bool Required)
#   id        string Computed           (random token, fwHelper.BuildToken())
#   rule_list list of objects Computed  (domain / type / rule_id / scene_id)
#
# The data source does not expose Offset / Limit / TotalCount: the provider
# pages internally and returns the full rule_list.
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it yields a tuple and fails with "expected object type,
# found tuple"), so rule_list is not mocked explicitly; the plan-phase schema
# check exercises the nested filters block, and apply verifies the configuration
# is accepted, the mocked id resolves and outputs/references resolve.

override_data {
  target = data.tencentcloud_waf_custom_page_rule.full
  values = {
    id      = "mock-custom-page-rule-full"
    page_id = "1765432101"
  }
}

override_data {
  target = data.tencentcloud_waf_custom_page_rule.minimal
  values = {
    id      = "mock-custom-page-rule-minimal"
    page_id = "1765432102"
  }
}

# Plan-phase schema check: provider validates configuration against the schema
# during plan, so this exercises real schema acceptance of page_id and the
# nested filters list-of-objects argument.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.full.page_id == "1765432101"
    error_message = "required argument page_id should be accepted by the schema"
  }

  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.full.filters) == 2 && data.tencentcloud_waf_custom_page_rule.full.filters[0].name == "Domain" && data.tencentcloud_waf_custom_page_rule.full.filters[0].exact_match == true && data.tencentcloud_waf_custom_page_rule.full.filters[1].name == "RuleID" && data.tencentcloud_waf_custom_page_rule.full.filters[1].exact_match == false
    error_message = "optional nested filters (name / values / exact_match) should plan correctly"
  }

  assert {
    condition     = tolist(data.tencentcloud_waf_custom_page_rule.full.filters[0].values) == tolist(["mock.example.com"]) && tolist(data.tencentcloud_waf_custom_page_rule.full.filters[1].values) == tolist(["1234567890"])
    error_message = "filters values list should keep the configured domain / rule id values"
  }
}

# Optional argument omitted: page_id alone must pass plan.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.minimal.page_id == "1765432102" && data.tencentcloud_waf_custom_page_rule.minimal.filters == null
    error_message = "minimal config with only required page_id should pass plan with filters left null"
  }
}

run "apply_full_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.full.id == "mock-custom-page-rule-full" && data.tencentcloud_waf_custom_page_rule.full.id != "" && output.full_id == "mock-custom-page-rule-full"
    error_message = "data source id should be the mocked token and resolve through the output"
  }

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.full.page_id == "1765432101"
    error_message = "page_id should keep the configured value"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.minimal.id == "mock-custom-page-rule-minimal" && data.tencentcloud_waf_custom_page_rule.minimal.id != "" && output.minimal_id == "mock-custom-page-rule-minimal"
    error_message = "minimal data source id should be the mocked token and resolve through the output"
  }

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.minimal.page_id == "1765432102" && output.minimal_page_id == "1765432102"
    error_message = "minimal page_id should keep the configured value and resolve through the output"
  }
}
