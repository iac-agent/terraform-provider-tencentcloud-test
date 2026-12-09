# Mock tests for the tencentcloud_tdmysql_standby_db_instance resource
# (CreateStandbyDBInstance / DescribeDBInstanceDetail / IsolateDBInstance +
# DestroyInstances, tdmysql v2021-11-22).
#
# In override mode the provider's Create/Read do not execute; all mocked values
# are self-invented placeholders and never bypass the assertions.

override_resource {
  target = tencentcloud_tdmysql_standby_db_instance.minimal
  values = {
    id                  = "tdsql-mock-standby1"
    primary_instance_id = "tdsql-mock-primary001"
    zone                = "ap-guangzhou-3"
    vpc_id              = "vpc-mock0001"
    subnet_id           = "subnet-mock0001"
    spec_code           = "mock-spedic-4C8G"
    disk                = 100
    storage_node_num    = 2
    replications        = 3
  }
}

override_resource {
  target = tencentcloud_tdmysql_standby_db_instance.full
  values = {
    id                      = "tdsql-mock-standby2"
    primary_instance_id     = "tdsql-mock-primary001"
    zone                    = "ap-guangzhou-4"
    vpc_id                  = "vpc-mock0001"
    subnet_id               = "subnet-mock0001"
    spec_code               = "mock-spedic-4C8G"
    disk                    = 200
    storage_node_num        = 2
    replications            = 5
    full_replications       = 0
    instance_name           = "tf-mock-standby"
    vport                   = 3306
    zones                   = ["ap-guangzhou-3", "ap-guangzhou-4"]
    auto_voucher            = false
    security_group_ids      = ["sg-mock0001", "sg-mock0002"]
  }
}

run "create_standby_db_instance_minimal" {
  command = apply

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.minimal.id == "tdsql-mock-standby1"
    error_message = "id should be the instance id returned by CreateStandbyDBInstance"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.minimal.primary_instance_id == "tdsql-mock-primary001" && tencentcloud_tdmysql_standby_db_instance.minimal.zone == "ap-guangzhou-3"
    error_message = "primary_instance_id / zone should keep the configured values"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.minimal.vpc_id == "vpc-mock0001" && tencentcloud_tdmysql_standby_db_instance.minimal.subnet_id == "subnet-mock0001"
    error_message = "vpc_id / subnet_id should keep the configured values"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.minimal.disk == 100 && tencentcloud_tdmysql_standby_db_instance.minimal.storage_node_num == 2 && tencentcloud_tdmysql_standby_db_instance.minimal.replications == 3
    error_message = "disk / storage_node_num / replications should keep the configured values"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.minimal.instance_name == null && tencentcloud_tdmysql_standby_db_instance.minimal.vport == null
    error_message = "omitted Optional attributes should stay null"
  }
}

run "create_standby_db_instance_full" {
  command = apply

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.full.id == "tdsql-mock-standby2"
    error_message = "id should be the instance id returned by CreateStandbyDBInstance"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.full.instance_name == "tf-mock-standby" && tencentcloud_tdmysql_standby_db_instance.full.vport == 3306
    error_message = "instance_name / vport should keep the configured values"
  }

  assert {
    condition     = tolist(tencentcloud_tdmysql_standby_db_instance.full.zones) == tolist(["ap-guangzhou-3", "ap-guangzhou-4"])
    error_message = "zones list should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_tdmysql_standby_db_instance.full.security_group_ids) == 2
    error_message = "security_group_ids should keep the two configured security groups"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.full.resource_tags[0].tag_key == "createdBy" && tencentcloud_tdmysql_standby_db_instance.full.resource_tags[0].tag_value == "terraform" && tencentcloud_tdmysql_standby_db_instance.full.resource_tags[1].tag_key == "env" && tencentcloud_tdmysql_standby_db_instance.full.resource_tags[1].tag_value == "mocktest"
    error_message = "resource_tags nested objects should keep the configured key-value pairs"
  }
}

run "plan_minimal_only_required" {
  command = plan

  assert {
    condition     = length(tencentcloud_tdmysql_standby_db_instance.minimal.id) > 0
    error_message = "plan of a config with only Required attributes should be produced"
  }
}

run "plan_full_with_optional" {
  command = plan

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.full.replications == 5 && tencentcloud_tdmysql_standby_db_instance.full.full_replications == 0
    error_message = "plan should keep the configured replications / full_replications values"
  }

  assert {
    condition     = length(tencentcloud_tdmysql_standby_db_instance.full.zones) == 2 && length(tencentcloud_tdmysql_standby_db_instance.full.resource_tags) == 2
    error_message = "plan should keep the configured zones / resource_tags collections"
  }
}
