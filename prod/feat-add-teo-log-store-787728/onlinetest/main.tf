provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# tencentcloud_teo_log_store (CreateLogStore / DescribeLogStores /
# ModifyLogStore / DeleteLogStore, teo v20220901).
#
#   zone_id        string  Required  RequiresReplace (dependency id via var)
#   log_type       string  Required  RequiresReplace
#   area           string  Required  RequiresReplace
#   retention_days int     Required  in-place update via ModifyLogStore
#   id             string  Computed  (LogStoreId returned by CreateLogStore)
#
# A TEO zone cannot be self-created here (zone creation requires owning and
# verifying a domain), so the zone id comes from the required variable
# var.zone_id (filled with an existing zone id at execution time). The log
# store itself is created and destroyed by this test — no existing resource is
# referenced or modified, and `terraform test` destroys it at the end.
# ==============================================================================

resource "tencentcloud_teo_log_store" "example" {
  zone_id        = var.zone_id
  log_type       = var.log_type
  area           = var.area
  retention_days = var.retention_days
}

output "log_store_id" {
  description = "Cloud-side LogStoreId of the created TEO log store."
  value       = tencentcloud_teo_log_store.example.id
}

output "log_store_zone_id" {
  description = "Read-back zone id of the created TEO log store."
  value       = tencentcloud_teo_log_store.example.zone_id
}

output "log_store_retention_days" {
  description = "Read-back retention period (days) of the created TEO log store."
  value       = tencentcloud_teo_log_store.example.retention_days
}
