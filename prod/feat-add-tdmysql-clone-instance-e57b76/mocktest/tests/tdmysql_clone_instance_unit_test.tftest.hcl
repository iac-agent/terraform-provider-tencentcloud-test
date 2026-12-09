# Mock tests for the tencentcloud_tdmysql_clone_instance resource
# (CreateCloneInstance / DescribeDBInstanceDetail, TDSQL-C for MySQL
# tdmysql v2021-11-22).
#
# In override mode the provider's Create/Read/Update never run against the
# cloud; the real value of these tests is the schema-level plan validation:
# the provider must accept the required CreateCloneInstance inputs, the
# Optional+Computed attributes must default cleanly, and outputs/interpolations
# must resolve.

override_resource {
  target = tencentcloud_tdmysql_clone_instance.full
  values = {
    id = "tdsqlc-mock-clone-full"
  }
}

override_resource {
  target = tencentcloud_tdmysql_clone_instance.minimal
  values = {
    id = "tdsqlc-mock-clone-min"
  }
}

override_resource {
  target = tencentcloud_tdmysql_clone_instance.from_vars
  values = {
    id            = "tdsqlc-mock-clone-vars"
    instance_name = "mock-clone-via-locals"
  }
}

override_resource {
  target = tencentcloud_tdmysql_clone_instance.update_in_place
  values = {
    id = "tdsqlc-mock-clone-upd"
  }
}

override_resource {
  target = tencentcloud_tdmysql_clone_instance.update_spec
  values = {
    id = "tdsqlc-mock-clone-spec"
  }
}

# Full configuration is accepted by the schema, id is populated and outputs /
# Optional+Computed attributes resolve to the mocked values.
run "create_full_clone" {
  command = apply

  assert {
    condition     = output.full_clone_id == "tdsqlc-mock-clone-full"
    error_message = "clone instance id should be the mocked instance id"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.full.zone == "ap-guangzhou-3"
    error_message = "zone should keep the configured availability zone"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.full.spec_code == "c4s4.2xlarge"
    error_message = "spec_code should keep the configured purchase specification"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.full.disk == 200
    error_message = "disk should keep the configured capacity"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.full.storage_node_num == 2
    error_message = "storage_node_num should keep the configured node number"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.full.source_instance_id == "tdsqlc-mock-source01"
    error_message = "source_instance_id should keep the configured source instance id"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.full.vport == 3307
    error_message = "vport should keep the configured port"
  }

  assert {
    condition     = length(tencentcloud_tdmysql_clone_instance.full.zones) == 2
    error_message = "zones should keep the configured multi availability zone list"
  }

  assert {
    condition     = contains(tencentcloud_tdmysql_clone_instance.full.zones, "ap-guangzhou-4")
    error_message = "zones should contain the replica availability zone"
  }

  assert {
    condition     = length(tencentcloud_tdmysql_clone_instance.full.security_group_ids) == 1
    error_message = "security_group_ids should keep the configured security group"
  }

  assert {
    condition     = length(tencentcloud_tdmysql_clone_instance.full.resource_tags) == 1
    error_message = "resource_tags should keep the configured tag list"
  }
}

# Minimal configuration (only Required attributes) must still pass the plan.
run "create_minimal_clone" {
  command = apply

  assert {
    condition     = output.minimal_zones == null
    error_message = "zones should default to null when omitted"
  }
}

# Configuration built from variables/locals must be accepted and the
# interpolation resolved through the Optional+Computed instance_name.
run "create_clone_from_vars" {
  command = apply

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.from_vars.disk == 300
    error_message = "disk should keep the variable-driven disk value"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.from_vars.storage_node_num == 3
    error_message = "storage_node_num should keep the configured node number"
  }

  assert {
    condition     = output.from_vars_name == "mock-clone-via-locals"
    error_message = "instance_name should resolve the locals interpolation to the mocked name"
  }
}

# In-place port/name/security-group update path is accepted by the schema.
run "update_clone_in_place" {
  command = apply

  assert {
    condition     = output.update_in_place_port == 3306
    error_message = "vport should keep the configured port for the in-place update scenario"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.update_in_place.instance_name == "mock-clone-before"
    error_message = "instance_name should keep the configured pre-update name"
  }
}

# In-place spec/hybrid update path is accepted by the schema.
run "update_clone_spec" {
  command = apply

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.update_spec.storage_type == "CLOUD_HSSD"
    error_message = "storage_type should keep the configured disk type"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.update_spec.full_replications == 2
    error_message = "full_replications should keep the configured replica number"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.update_spec.hybrid_node_num == 2
    error_message = "hybrid_node_num should keep the configured peer node number"
  }
}

# Required disk accepts a different valid value (plan keeps it verbatim).
run "disk_value_variation" {
  command = plan

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.minimal.disk == 100
    error_message = "disk should keep the configured capacity in the plan"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.minimal.source_instance_id == "tdsqlc-mock-source02"
    error_message = "source_instance_id should keep the configured source instance in the plan"
  }
}
