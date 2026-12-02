# Online tests for the tencentcloud_csip_custom_risk_rules data source
# (DescribeCustomRiskRules, CSIP v2022-11-21).
#
# The data source is read-only: it only queries DescribeCustomRiskRules and
# creates no cloud resources, so these runs leave no residue and need no
# destroy. Assertions target the real cloud responses:
#   - unfiltered query returns a well-formed risk_rule_list;
#   - sorted query keeps the configured order / by options;
#   - filtered query keeps the configured member_id / filters.
# Empty result lists are valid cloud responses, so well-formedness is
# asserted instead of non-emptiness.

run "query_all_custom_risk_rules" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_csip_custom_risk_rules.all.id) > 0
    error_message = "the data source id (random token) should not be empty"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_custom_risk_rules.all.risk_rule_list : try(length(r.rule_id) > 0, false)])
    error_message = "every returned risk rule should carry a non-empty rule_id"
  }

  assert {
    condition = alltrue([
      for r in data.tencentcloud_csip_custom_risk_rules.all.risk_rule_list :
      alltrue([for t in r.standard_terms : can([for v in t.terms : v])])
    ])
    error_message = "every returned risk rule should carry a well-formed standard_terms list"
  }

  assert {
    condition     = alltrue([for it in data.tencentcloud_csip_custom_risk_rules.all.provider_list : try(length(it.value) > 0, false)])
    error_message = "every returned provider option should carry a value"
  }
}

run "query_sorted_custom_risk_rules" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_csip_custom_risk_rules.sorted.id) > 0
    error_message = "the sorted data source id (random token) should not be empty"
  }

  assert {
    condition     = data.tencentcloud_csip_custom_risk_rules.sorted.order == "desc" && data.tencentcloud_csip_custom_risk_rules.sorted.by == "update_time"
    error_message = "order / by should keep the configured sort options"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_custom_risk_rules.sorted.risk_rule_list : try(length(r.rule_id) > 0, false)])
    error_message = "every returned risk rule should carry a non-empty rule_id"
  }
}

run "query_filtered_custom_risk_rules" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_csip_custom_risk_rules.filtered.id) > 0
    error_message = "the filtered data source id (random token) should not be empty"
  }

  assert {
    condition     = length(var.member_id) == 0 || data.tencentcloud_csip_custom_risk_rules.filtered.member_id == var.member_id
    error_message = "member_id should keep the configured member list when provided"
  }

  assert {
    condition = (
      data.tencentcloud_csip_custom_risk_rules.filtered.filters[0].name == "Status" &&
      data.tencentcloud_csip_custom_risk_rules.filtered.filters[0].values == tolist(["SUCCESS", "FAILED", "USER_CANCELED", "CHECKING"]) &&
      data.tencentcloud_csip_custom_risk_rules.filtered.filters[0].exact_match == "1"
    )
    error_message = "filters should keep the configured name / values / exact_match"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_custom_risk_rules.filtered.risk_rule_list : try(length(r.rule_id) > 0, false)])
    error_message = "every returned risk rule should carry a non-empty rule_id"
  }
}
