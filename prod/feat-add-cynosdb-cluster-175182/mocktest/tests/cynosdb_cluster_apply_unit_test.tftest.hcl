# Apply tests for tencentcloud_cynosdb_cluster with override_resource.
#
# override_resource supplies the Computed identity/read-only attributes (id,
# cluster_status, charset, create_time); configured arguments keep their
# configured values. Mock values are self-invented placeholders.
#
# Coverage:
#  1. apply with the full config (auto_voucher = 1) -> config accepted,
#     identity/outputs resolve, configured auto_voucher survives into state;
#  2. apply with the minimal config (auto_voucher omitted) -> config accepted,
#     identity/outputs resolve. (The default 0 of the omitted auto_voucher is
#     asserted in the plan test file, because override_resource replaces the
#     planned object wholesale.)

override_resource {
  target = tencentcloud_cynosdb_cluster.full
  values = {
    id             = "cynosdbmysql-mock0001"
    cluster_status = "running"
    charset        = "utf8"
    create_time    = "2025-09-20 10:00:00"
    storage_used   = 1024
  }
}

override_resource {
  target = tencentcloud_cynosdb_cluster.minimal
  values = {
    id             = "cynosdbmysql-mock0002"
    cluster_status = "running"
    charset        = "utf8"
    create_time    = "2025-09-20 11:00:00"
    storage_used   = 512
  }
}

run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_cynosdb_cluster.full.id == "cynosdbmysql-mock0001" && output.full_id == "cynosdbmysql-mock0001"
    error_message = "resource id and output.full_id should resolve to the mocked identity"
  }

  assert {
    condition     = tencentcloud_cynosdb_cluster.full.auto_voucher == 1 && output.full_auto_voucher == 1
    error_message = "configured auto_voucher = 1 should survive into state and resolve through output"
  }

  assert {
    condition     = tencentcloud_cynosdb_cluster.full.cluster_status == "running" && tencentcloud_cynosdb_cluster.full.available_zone == "ap-guangzhou-4"
    error_message = "mocked computed cluster_status and configured available_zone should resolve"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_cynosdb_cluster.minimal.id == "cynosdbmysql-mock0002" && output.minimal_id == "cynosdbmysql-mock0002"
    error_message = "minimal resource identity should resolve through state and output"
  }

  assert {
    condition     = tencentcloud_cynosdb_cluster.minimal.cluster_name == "tf-mock-cynosdb-minimal" && tencentcloud_cynosdb_cluster.minimal.db_version == "8.0"
    error_message = "Required arguments cluster_name / db_version should keep configured values in state"
  }
}
