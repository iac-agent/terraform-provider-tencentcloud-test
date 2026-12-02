# Online test for the tencentcloud_csip_risk_detail_list data source
# (DescribeRiskDetailList, CSIP 2022-11-21). No mock override is used: both
# data sources are read from the real cloud of the executing account. The
# queries are read-only, so `terraform test` destroys nothing and leaves no
# residue.
#
# A rule may legitimately have no risk details on a fresh account, therefore
# the item-level asserts are written with `alltrue([... for ...])` so they
# hold for an empty list as well and only reject malformed items returned by
# the cloud.

run "query_all_risk_details" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.all.id != ""
    error_message = "data source id should be a non-empty random token, got: ${data.tencentcloud_csip_risk_detail_list.all.id}"
  }

  # --- query inputs are kept in state ---
  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.all.risk_rule_id == var.risk_rule_id
    error_message = "risk_rule_id should keep the required query condition"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.all.order == "DESC" && data.tencentcloud_csip_risk_detail_list.all.by == "RiskLevel"
    error_message = "order / by should keep the configured sort options"
  }

  # --- every risk detail item returned by the cloud is well-formed ---
  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.all.asset_risk_detail_list : r.risk_rule_id != ""])
    error_message = "each risk detail should carry a non-empty risk_rule_id"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.all.asset_risk_detail_list : r.instance_id != ""])
    error_message = "each risk detail should carry a non-empty instance_id"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.all.asset_risk_detail_list : r.create_time != "" && r.update_time != ""])
    error_message = "each risk detail should carry non-empty create_time / update_time"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.all.asset_risk_detail_list : r.risk_status >= 0 && r.risk_id >= 0])
    error_message = "each risk detail should carry non-negative risk_status / risk_id"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.all.asset_risk_detail_list : r.provider != "" && r.asset_type != ""])
    error_message = "each risk detail should carry a non-empty provider / asset_type"
  }
}

run "query_filtered_risk_details" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.id != ""
    error_message = "filtered data source id should be a non-empty random token, got: ${data.tencentcloud_csip_risk_detail_list.filtered.id}"
  }

  # --- the Status filter with exact match is sent and kept in state ---
  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.risk_rule_id == var.risk_rule_id
    error_message = "filtered risk_rule_id should keep the required query condition"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.filters[0].name == "Status"
    error_message = "filters[0].name should be Status"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.filters[0].values == tolist([var.status_filter_value])
    error_message = "filters[0].values should keep the configured status value ${var.status_filter_value}"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.filters[0].exact_match == "1"
    error_message = "filters[0].exact_match should keep the configured exact match flag"
  }

  assert {
    condition     = data.tencentcloud_csip_risk_detail_list.filtered.order == "ASC" && data.tencentcloud_csip_risk_detail_list.filtered.by == "RiskTime"
    error_message = "filtered order / by should keep the configured sort options"
  }

  # --- every risk detail item of the filtered read is well-formed ---
  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.filtered.asset_risk_detail_list : r.risk_rule_id != "" && r.instance_id != ""])
    error_message = "each filtered risk detail should carry non-empty risk_rule_id / instance_id"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.filtered.asset_risk_detail_list : r.risk_status >= 0 && r.risk_id >= 0])
    error_message = "each filtered risk detail should carry non-negative risk_status / risk_id"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_csip_risk_detail_list.filtered.asset_risk_detail_list : r.provider != "" && r.asset_type != ""])
    error_message = "each filtered risk detail should carry a non-empty provider / asset_type"
  }
}
