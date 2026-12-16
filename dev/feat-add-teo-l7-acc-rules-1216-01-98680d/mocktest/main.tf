provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the required zone_id, optional filters omitted.
data "tencentcloud_teo_l7_acc_rules_1216_01" "minimal" {
  zone_id = "zone-mock0001"
}

# Query with the optional filters populated (rule-id filter).
data "tencentcloud_teo_l7_acc_rules_1216_01" "filtered" {
  zone_id = "zone-mock0001"
  filters = [
    {
      name   = "rule-id"
      values = ["rule-mock0001"]
    },
  ]
}

output "minimal_rules_count" {
  value = length(data.tencentcloud_teo_l7_acc_rules_1216_01.minimal.rules)
}

output "filtered_rule_ids" {
  value = [for r in data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.rules : r.rule_id]
}

output "filtered_first_rule_name" {
  value = length(data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.rules) > 0 ? data.tencentcloud_teo_l7_acc_rules_1216_01.filtered.rules[0].rule_name : ""
}
