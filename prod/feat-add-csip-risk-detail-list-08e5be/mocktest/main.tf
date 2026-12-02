provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

data "tencentcloud_csip_risk_detail_list" "all" {
  risk_rule_id = "rule-10000001"
  order        = "DESC"
  by           = "RiskTime"
}

data "tencentcloud_csip_risk_detail_list" "filtered" {
  risk_rule_id = "rule-20000002"
  member_id    = ["mem-20000002"]
  instance_id  = "ins-20000002"

  filters = [
    {
      name        = "Status"
      values      = ["SUCCESS"]
      exact_match = "1"
    }
  ]

  order = "ASC"
  by    = "RiskLevel"
}
