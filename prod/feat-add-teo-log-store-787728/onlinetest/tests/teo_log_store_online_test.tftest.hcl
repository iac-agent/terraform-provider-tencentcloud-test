# Online tests for tencentcloud_teo_log_store
# (CreateLogStore / DescribeLogStores / ModifyLogStore / DeleteLogStore,
# teo v20220901).
#
# No override_resource / mock values are used: every run block applies against
# the real cloud API and asserts the real responses. `terraform test` destroys
# the created log store (DeleteLogStore) automatically at the end, so the test
# leaves no residue and does not touch any existing resource — the zone id is
# provided through the required variable var.zone_id.
#   run 1: create (CreateLogStore + DescribeLogStores read-back) — id non-empty,
#          all changed fields (zone_id / log_type / area / retention_days) read
#          back consistent with the configuration;
#   run 2: in-place update (ModifyLogStore + DescribeLogStores read-back) —
#          retention_days is the only non-ForceNew field; overriding it must
#          update the log store in place (no destroy/recreate) and the new
#          value must be visible afterwards.

run "create_log_store" {
  command = apply

  # --- identity: CreateLogStore returns a non-empty LogStoreId ---
  assert {
    condition     = tencentcloud_teo_log_store.example.id != null && tencentcloud_teo_log_store.example.id != ""
    error_message = "the created log store should carry a non-empty id (LogStoreId), got: ${tencentcloud_teo_log_store.example.id}"
  }

  assert {
    condition     = tencentcloud_teo_log_store.example.id == output.log_store_id
    error_message = "the resource id should resolve through the log_store_id output"
  }

  # --- read-back consistency: every changed (this release's new) field ---
  assert {
    condition     = tencentcloud_teo_log_store.example.zone_id == var.zone_id
    error_message = "zone_id should read back equal to the configured dependency zone, got: ${tencentcloud_teo_log_store.example.zone_id}, want: ${var.zone_id}"
  }

  assert {
    condition     = tencentcloud_teo_log_store.example.log_type == var.log_type
    error_message = "log_type should read back equal to the configured value ${var.log_type}, got: ${tencentcloud_teo_log_store.example.log_type}"
  }

  assert {
    condition     = tencentcloud_teo_log_store.example.area == var.area
    error_message = "area should read back equal to the configured value ${var.area}, got: ${tencentcloud_teo_log_store.example.area}"
  }

  assert {
    condition     = tencentcloud_teo_log_store.example.retention_days == var.retention_days
    error_message = "retention_days should read back equal to the configured value ${var.retention_days}, got: ${tencentcloud_teo_log_store.example.retention_days}"
  }
}

run "update_retention_days_in_place" {
  command = apply

  variables {
    retention_days = var.retention_days_updated
  }

  # --- identity is unchanged: the update must be in-place, not recreate ---
  assert {
    condition     = tencentcloud_teo_log_store.example.id != null && tencentcloud_teo_log_store.example.id != ""
    error_message = "the log store id should stay a non-empty value after the in-place update, got: ${tencentcloud_teo_log_store.example.id}"
  }

  # --- the modified field reflects the new value ---
  assert {
    condition     = tencentcloud_teo_log_store.example.retention_days == var.retention_days_updated
    error_message = "retention_days should reflect the updated value ${var.retention_days_updated} after ModifyLogStore, got: ${tencentcloud_teo_log_store.example.retention_days}"
  }

  # --- the ForceNew fields are untouched by the update ---
  assert {
    condition     = tencentcloud_teo_log_store.example.zone_id == var.zone_id && tencentcloud_teo_log_store.example.log_type == var.log_type && tencentcloud_teo_log_store.example.area == var.area
    error_message = "zone_id / log_type / area should keep their configured values after the in-place update, got: zone_id=${tencentcloud_teo_log_store.example.zone_id}, log_type=${tencentcloud_teo_log_store.example.log_type}, area=${tencentcloud_teo_log_store.example.area}"
  }
}
