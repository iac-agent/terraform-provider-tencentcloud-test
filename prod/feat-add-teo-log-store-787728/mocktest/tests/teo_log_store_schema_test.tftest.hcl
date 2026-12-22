# Schema-level (plan) tests for tencentcloud_teo_log_store
# (teo v20220901). This file intentionally contains no override_resource
# block: the value under test is the provider schema itself, i.e. that the
# configuration with the four Required arguments (zone_id / log_type / area /
# retention_days) is accepted and kept by the provider during plan.

run "plan_standard_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_teo_log_store.standard.zone_id == "zone-mock0001" && tencentcloud_teo_log_store.standard.log_type == "l7-access-logs" && tencentcloud_teo_log_store.standard.area == "mainland"
    error_message = "plan should keep the configured string Required arguments zone_id/log_type/area"
  }

  assert {
    condition     = tencentcloud_teo_log_store.standard.retention_days == 31
    error_message = "plan should keep the configured numeric Required argument retention_days"
  }
}

run "plan_alternative_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_teo_log_store.alternative.zone_id == "zone-mock0002" && tencentcloud_teo_log_store.alternative.log_type == "web-attack" && tencentcloud_teo_log_store.alternative.area == "overseas"
    error_message = "plan should accept the alternative documented values of the string Required arguments"
  }

  assert {
    condition     = tencentcloud_teo_log_store.alternative.retention_days == 365
    error_message = "plan should accept retention_days = 365 (longest documented retention)"
  }
}
