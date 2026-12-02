provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query all custom risk rules (DescribeCustomRiskRules) with no filter.
data "tencentcloud_csip_custom_risk_rules" "all" {}

# Query with the sort options only (order / by).
data "tencentcloud_csip_custom_risk_rules" "sorted" {
  order = "desc"
  by    = "update_time"
}

# Query scoped by member_id (only sent when provided) and filtered by the
# documented Status filter with exact match.
data "tencentcloud_csip_custom_risk_rules" "filtered" {
  member_id = length(var.member_id) > 0 ? var.member_id : null

  filters = [
    {
      name        = "Status"
      values      = ["SUCCESS", "FAILED", "USER_CANCELED", "CHECKING"]
      exact_match = "1"
    }
  ]
}
