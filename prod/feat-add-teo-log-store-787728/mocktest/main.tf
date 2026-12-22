provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_teo_log_store
# (CreateLogStore / DescribeLogStores / ModifyLogStore / DeleteLogStore,
# teo v20220901).
#
# Schema per the authoritative resource data — every configurable attribute is
# Required (no Optional defaults):
#   zone_id        string  Required  (ForceNew: replace on change)
#   log_type       string  Required  (ForceNew: replace on change)
#   area           string  Required  (ForceNew: replace on change)
#   retention_days int     Required  (in-place update via ModifyLogStore)
#   id             string  Computed  (LogStoreId returned by CreateLogStore)
#
# Mock tests never reach the real cloud API.
# ==============================================================================

# Standard configuration: Layer-7 access logs in the Chinese mainland with the
# shortest retention period.
resource "tencentcloud_teo_log_store" "standard" {
  zone_id        = "zone-mock0001"
  log_type       = "l7-access-logs"
  area           = "mainland"
  retention_days = 31
}

# Alternative configuration: managed rule logs, overseas data region, longer
# retention — exercises the other documented value sets of every argument.
resource "tencentcloud_teo_log_store" "alternative" {
  zone_id        = "zone-mock0002"
  log_type       = "web-attack"
  area           = "overseas"
  retention_days = 365
}

output "standard_id" {
  value = tencentcloud_teo_log_store.standard.id
}

output "standard_retention_days" {
  value = tencentcloud_teo_log_store.standard.retention_days
}

output "alternative_id" {
  value = tencentcloud_teo_log_store.alternative.id
}
