# Mock tests for the tencentcloud_csip_risk_detail_list data source
# (DescribeRiskDetailList, CSIP v2022-11-21).
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected
# object type, found tuple", and function calls such as tolist are not allowed
# inside override_data), so asset_risk_detail_list is not mocked explicitly
# and stays an empty list. The scalar attributes (id and the query inputs) are
# asserted directly, and the list element mapping is covered by Go unit tests
# in the provider repository.

override_data {
  target = data.tencentcloud_csip_risk_detail_list.all
  values = {
    id           = "mock-risk-detail-list-all"
    risk_rule_id = "rule-10000001"
    order        = "DESC"
    by           = "RiskTime"
  }
}

override_data {
  target = data.tencentcloud_csip_risk_detail_list.filtered
  values = {
    id           = "mock-risk-detail-list-filtered"
    risk_rule_id = "rule-20000002"
    instance_id  = "ins-20000002"
    order        = "ASC"
    by           = "RiskLevel"
  }
}

run "query_all_risk_details" {
  command = apply

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.all.id == "mock-risk-detail-list-all"
    error_message = "data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.all.risk_rule_id == "rule-10000001"
    error_message = "risk_rule_id should keep the required query condition"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.all.order == "DESC" && data.tencentcloud_csip_risk_detail_list.all.by == "RiskTime"
    error_message = "order / by should keep the configured sort options"
  }

  assert {
    condition     = length(data.tencentcloud_csip_risk_detail_list.all.asset_risk_detail_list) == 0
    error_message = "asset_risk_detail_list should be an empty list when not mockable"
  }
}

run "query_filtered_risk_details" {
  command = apply

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.id == "mock-risk-detail-list-filtered"
    error_message = "filtered data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.member_id == tolist(["mem-20000002"])
    error_message = "member_id should keep the configured member list"
  }

  assert {
    condition = data.tencentcloud_csip_risk_detail_list.filtered.filters[0].name == "Status" && data.tencentcloud_csip_risk_detail_list.filtered.filters[0].values == tolist(["SUCCESS"]) && data.tencentcloud_csip_risk_detail_list.filtered.filters[0].exact_match == "1"
    error_message = "filters should keep the configured name / values / exact_match"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.instance_id == "ins-20000002" && data.tencentcloud_csip_risk_detail_list.filtered.order == "ASC" && data.tencentcloud_csip_risk_detail_list.filtered.by == "RiskLevel"
    error_message = "instance_id / order / by should keep the configured query options"
  }
}
