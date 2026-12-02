provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Read-only online test for the tencentcloud_csip_risk_detail_list data source
# (DescribeRiskDetailList, CSIP 2022-11-21). Both blocks only query the real
# cloud — nothing is created, so `terraform test` leaves no residue behind.
#
# The first block queries every risk detail of the given risk rule with a
# deterministic sort; the second one exercises the `Status` filter with the
# exact-match flag using a value provided at execution time.

data "tencentcloud_csip_risk_detail_list" "all" {
  risk_rule_id = var.risk_rule_id
  order        = "DESC"
  by           = "RiskLevel"
}

data "tencentcloud_csip_risk_detail_list" "filtered" {
  risk_rule_id = var.risk_rule_id

  filters = [
    {
      name        = "Status"
      values      = [var.status_filter_value]
      exact_match = "1"
    },
  ]

  order = "ASC"
  by    = "RiskTime"
}
