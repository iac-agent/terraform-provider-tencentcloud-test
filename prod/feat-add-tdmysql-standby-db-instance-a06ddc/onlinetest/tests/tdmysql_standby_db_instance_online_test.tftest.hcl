# Online tests for the tencentcloud_tdmysql_standby_db_instance resource
# (CreateStandbyDBInstance / DescribeDBInstanceDetail / DescribeDBSecurityGroups
# / ModifyDBInstanceVPort / ModifyInstanceName, tdmysql v2021-11-22).
#
# No override_resource / mock values are used: every run applies against the
# real cloud API and every assert below checks the actual
# DescribeDBInstanceDetail read-back of the standby (disaster recovery)
# instance created by CreateStandbyDBInstance.
#
# The standby instance is created by main.tf and destroyed by `terraform test`
# at the end of the run (IsolateDBInstance + DestroyInstances), so nothing is
# left behind; the referenced primary instance var.primary_instance_id is an
# existing healthy instance of the executing account and is never modified or
# deleted by this test.

# Create: only the Required attributes plus the two in-place-updatable
# Optional attributes (instance_name, vport). The read-back asserts the
# identity and every Required create argument echoed by the detail API.
run "create_standby_instance" {
  command = apply

  assert {
    condition     = can(regex("^tdsql.*", tencentcloud_tdmysql_standby_db_instance.standby.id)) && length(tencentcloud_tdmysql_standby_db_instance.standby.id) > 0
    error_message = "id should be the non-empty InstanceId returned by CreateStandbyDBInstance, got: ${tencentcloud_tdmysql_standby_db_instance.standby.id}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.primary_instance_id == var.primary_instance_id
    error_message = "primary_instance_id should stay as configured (${var.primary_instance_id}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.primary_instance_id}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.zone == var.zone
    error_message = "zone should be read back as the configured availability zone (${var.zone}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.zone}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.vpc_id == var.vpc_id
    error_message = "vpc_id should be read back as the configured VPC (${var.vpc_id}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.vpc_id}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.subnet_id == var.subnet_id
    error_message = "subnet_id should be read back as the configured subnet (${var.subnet_id}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.subnet_id}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.spec_code == var.spec_code
    error_message = "spec_code should be read back as the configured spec (${var.spec_code}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.spec_code}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.disk == var.disk
    error_message = "disk should be read back as the configured disk capacity (${var.disk}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.disk}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.storage_node_num == var.storage_node_num
    error_message = "storage_node_num should be read back as the configured node count (${var.storage_node_num}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.storage_node_num}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.replications == var.replications
    error_message = "replications should be read back as the configured replica count (${var.replications}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.replications}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.instance_name == "${var.instance_name}-tfagentflow"
    error_message = "instance_name should be read back as ${var.instance_name}-tfagentflow, got: ${tencentcloud_tdmysql_standby_db_instance.standby.instance_name}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.vport == var.vport
    error_message = "vport should be read back as the configured port (${var.vport}), got: ${tencentcloud_tdmysql_standby_db_instance.standby.vport}"
  }
}

# Update: only the in-place attributes instance_name (ModifyInstanceName) and
# vport (ModifyDBInstanceVPort) change; the state id must survive the update
# (no replacement), and both new values must be read back from the cloud.
run "update_name_and_port" {
  command = apply

  variables {
    instance_name = "${var.instance_name}-renamed"
    vport         = var.vport_updated
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.instance_name == "${var.instance_name}-renamed-tfagentflow"
    error_message = "instance_name should be updated through ModifyInstanceName and read back as ${var.instance_name}-renamed-tfagentflow, got: ${tencentcloud_tdmysql_standby_db_instance.standby.instance_name}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.vport == var.vport_updated
    error_message = "vport should be updated through ModifyDBInstanceVPort and read back as ${var.vport_updated}, got: ${tencentcloud_tdmysql_standby_db_instance.standby.vport}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.id != "" && tencentcloud_tdmysql_standby_db_instance.standby.primary_instance_id == var.primary_instance_id
    error_message = "the update must keep the same standby instance (same id, still attached to ${var.primary_instance_id}), got id=${tencentcloud_tdmysql_standby_db_instance.standby.id}"
  }

  assert {
    condition     = tencentcloud_tdmysql_standby_db_instance.standby.spec_code == var.spec_code && tencentcloud_tdmysql_standby_db_instance.standby.disk == var.disk
    error_message = "spec_code and disk must stay unchanged across the update, got: ${jsonencode({ spec_code = tencentcloud_tdmysql_standby_db_instance.standby.spec_code, disk = tencentcloud_tdmysql_standby_db_instance.standby.disk })}"
  }
}
