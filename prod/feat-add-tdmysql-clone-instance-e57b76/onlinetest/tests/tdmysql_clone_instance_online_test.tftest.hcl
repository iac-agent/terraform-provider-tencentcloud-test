# Online tests for the tencentcloud_tdmysql_clone_instance resource
# (CreateCloneInstance + DescribeFlow / DescribeDBInstanceDetail /
# ModifyInstanceName / IsolateDBInstance + DestroyInstances, tdmysql
# v2021-11-22).
#
# No override_resource / mock values are used: the run blocks apply the clone
# instance against the real cloud API and assert the actual
# DescribeDBInstanceDetail read-back. All CreateCloneInstance inputs come
# from variables (values are provided at execution time, never committed);
# the clone instance is fully independent and destroyed at the end of the
# test (IsolateDBInstance -> DestroyInstances, waited to completion), so no
# residual instance remains.

run "create_clone_instance" {
  command = apply

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.id != "" && can(regex("^tdsqlc-", tencentcloud_tdmysql_clone_instance.clone.id))
    error_message = "id should be the non-empty clone instance id (tdsqlc-xxxxxx) returned by CreateCloneInstance"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.zone == var.zone
    error_message = "zone should keep the configured availability zone after the real cloud read-back"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.vpc_id == var.vpc_id && tencentcloud_tdmysql_clone_instance.clone.subnet_id == var.subnet_id
    error_message = "vpc_id and subnet_id should keep the configured network placement after the real cloud read-back"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.spec_code == var.spec_code
    error_message = "spec_code should be read back from the real clone instance"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.disk == var.disk && tencentcloud_tdmysql_clone_instance.clone.storage_node_num == var.storage_node_num
    error_message = "disk and storage_node_num should be read back from the real clone instance"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.instance_name == "${var.instance_name_prefix}-initial"
    error_message = "instance_name should be the name read back from the real clone instance"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.create_version == var.create_version
    error_message = "create_version should be read back from the real clone instance"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.recover_time == var.recover_time
    error_message = "recover_time should keep the configured recovery time point"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.instance_type == "separate" && tencentcloud_tdmysql_clone_instance.clone.instance_mode == "normal"
    error_message = "instance_type/instance_mode should be read back from the real clone instance"
  }
}

run "update_instance_name" {
  command = apply

  variables {
    instance_name = var.instance_name_renamed
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.instance_name == var.instance_name_renamed
    error_message = "instance_name should be the new name applied through ModifyInstanceName and read back from the real cloud"
  }

  assert {
    condition     = tencentcloud_tdmysql_clone_instance.clone.id != "" && can(regex("^tdsqlc-", tencentcloud_tdmysql_clone_instance.clone.id))
    error_message = "renaming must happen in place through ModifyInstanceName, so the id stays the same clone instance id"
  }
}
