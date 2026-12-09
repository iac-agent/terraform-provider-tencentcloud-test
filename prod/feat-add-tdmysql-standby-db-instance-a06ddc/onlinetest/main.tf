provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed suffix for every object created by this test, so the configuration
  # can never collide with an existing instance of the executing account.
  instance_name = "${var.instance_name}-tfagentflow"
}

# Standby (disaster recovery) instance of an existing TDSQL Boundless primary
# instance (DescribeDBInstanceDetail / DescribeDBSecurityGroups read-back).
#
# The primary instance is NOT created by this test: tdmysql primary instances
# are outside the scope of this provider branch, so var.primary_instance_id
# must point at an existing healthy primary instance of the executing account
# (read-only usage, it is never modified or deleted by this test).
#
# Only in-place-updatable Optional attributes are configured (instance_name,
# vport); every other Optional attribute stays unset so the create path and
# the read-back mapping are exercised without extra replace constraints.
# terraform test destroys the standby instance at the end of the run
# (IsolateDBInstance + DestroyInstances), so nothing is left behind.
resource "tencentcloud_tdmysql_standby_db_instance" "standby" {
  primary_instance_id = var.primary_instance_id
  zone                = var.zone
  vpc_id              = var.vpc_id
  subnet_id           = var.subnet_id
  spec_code           = var.spec_code
  disk                = var.disk
  storage_node_num    = var.storage_node_num
  replications        = var.replications
  instance_name       = local.instance_name
  vport               = var.vport
}
