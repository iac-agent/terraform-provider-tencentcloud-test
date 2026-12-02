# Mock tests for the tencentcloud_csip_custom_risk_rules data source
# (DescribeCustomRiskRules, CSIP v2022-11-21).

override_data {
  target = data.tencentcloud_csip_custom_risk_rules.all
  values = {
    id    = "mock-custom-risk-rules-all"
    order = "DESC"
    by    = "Severity"
  }
}

override_data {
  target = data.tencentcloud_csip_custom_risk_rules.filtered
  values = {
    id        = "mock-custom-risk-rules-filtered"
    member_id = ["mem-10000001"]
    order     = "ASC"
    by        = "RiskTitle"
  }
}

run "query_all_custom_risk_rules" {
  command = apply

  assert {
    condition     = data.tencentcloud_csip_custom_risk_rules.all.id == "mock-custom-risk-rules-all"
    error_message = "data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_csip_custom_risk_rules.all.order == "DESC" && data.tencentcloud_csip_custom_risk_rules.all.by == "Severity"
    error_message = "order / by should keep the configured sort options"
  }

  assert {
    condition     = length(data.tencentcloud_csip_custom_risk_rules.all.risk_rule_list) == 0
    error_message = "risk_rule_list should be an empty list when not mockable"
  }
}

run "query_filtered_custom_risk_rules" {
  command = apply

  assert {
    condition     = data.tencentcloud_csip_custom_risk_rules.filtered.id == "mock-custom-risk-rules-filtered"
    error_message = "filtered data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_csip_custom_risk_rules.filtered.member_id == tolist(["mem-10000001"])
    error_message = "member_id should keep the configured member list"
  }

  assert {
    condition = data.tencentcloud_csip_custom_risk_rules.filtered.filters[0].name == "Status" && data.tencentcloud_csip_custom_risk_rules.filtered.filters[0].values == tolist(["SUCCESS"]) && data.tencentcloud_csip_custom_risk_rules.filtered.filters[0].exact_match == "1"
    error_message = "filters should keep the configured name / values / exact_match"
  }

  assert {
    condition     = data.tencentcloud_csip_custom_risk_rules.filtered.order == "ASC" && data.tencentcloud_csip_custom_risk_rules.filtered.by == "RiskTitle"
    error_message = "filtered order / by should keep the configured sort options"
  }
}
