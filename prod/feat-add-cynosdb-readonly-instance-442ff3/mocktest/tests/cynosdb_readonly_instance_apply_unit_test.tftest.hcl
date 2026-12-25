# Apply tests for tencentcloud_cynosdb_readonly_instance with override_resource.
#
# override_resource supplies the Computed identity / read-only attributes (id,
# instance_id, instance_status, instance_storage_size); configured arguments
# keep their configured values. Mock values are self-invented placeholders, the
# provider Create/Read are not executed under override.
#
# Coverage:
#  1. apply with the full config (Required cluster_id / instance_name + all
#     Optional arguments) -> config accepted, identity/outputs resolve;
#  2. apply with the minimal config (only the two Required arguments) -> config
#     accepted, identity/outputs resolve.

override_resource {
  target = tencentcloud_cynosdb_readonly_instance.full
  values = {
    id                    = "cynosdbmysql-mockins0001"
    instance_id           = "cynosdbmysql-mockins0001"
    instance_status       = "running"
    instance_storage_size = 20
  }
}

override_resource {
  target = tencentcloud_cynosdb_readonly_instance.minimal
  values = {
    id                    = "cynosdbmysql-mockins0002"
    instance_id           = "cynosdbmysql-mockins0002"
    instance_status       = "running"
    instance_storage_size = 10
  }
}

run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.full.id == "cynosdbmysql-mockins0001" && output.full_id == "cynosdbmysql-mockins0001"
    error_message = "resource id and output.full_id should resolve to the mocked identity"
  }

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.full.instance_name == "tf-mock-readonly-full" && output.full_instance_name == "tf-mock-readonly-full" && tencentcloud_cynosdb_readonly_instance.full.instance_status == "running"
    error_message = "configured instance_name should survive into state, output should resolve, mocked computed instance_status should resolve"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.minimal.id == "cynosdbmysql-mockins0002" && output.minimal_id == "cynosdbmysql-mockins0002"
    error_message = "minimal resource identity should resolve through state and output"
  }

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.minimal.instance_name == "tf-mock-readonly-minimal" && tencentcloud_cynosdb_readonly_instance.minimal.cluster_id == "cynosdbmysql-mockcluster02"
    error_message = "Required arguments instance_name / cluster_id should keep configured values in state"
  }
}
