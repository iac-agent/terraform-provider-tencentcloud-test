provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_waf_custom_page_rule queries the rules that reference a WAF
# custom page (DescribeCustomPageRule, waf v20180125).
# Required arguments: page_id (string).
# Optional arguments: filters (list of {name, values, exact_match}).
# Note: the data source intentionally exposes only page_id / filters as inputs
# and rule_list as output; Offset / Limit are handled inside the provider
# paging loop and TotalCount is folded into the full rule_list.
# Mock tests never reach the real cloud API.

# Full query: page_id plus the Optional filters argument.
data "tencentcloud_waf_custom_page_rule" "full" {
  page_id = "1765432101"

  filters = [
    {
      name        = "Domain"
      values      = ["mock.example.com"]
      exact_match = true
    },
    {
      name        = "RuleID"
      values      = ["1234567890"]
      exact_match = false
    },
  ]
}

# Minimal query: only the Required page_id is set.
data "tencentcloud_waf_custom_page_rule" "minimal" {
  page_id = "1765432102"
}

output "full_id" {
  value = data.tencentcloud_waf_custom_page_rule.full.id
}

output "minimal_id" {
  value = data.tencentcloud_waf_custom_page_rule.minimal.id
}

output "minimal_page_id" {
  value = data.tencentcloud_waf_custom_page_rule.minimal.page_id
}
