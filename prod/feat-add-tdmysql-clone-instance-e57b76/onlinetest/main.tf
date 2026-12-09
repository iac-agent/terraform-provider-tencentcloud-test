provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_tdmysql_clone_instance resource
# (CreateCloneInstance / DescribeDBInstanceDetail / ModifyInstanceName /
# IsolateDBInstance + DestroyInstances, tdmysql v2021-11-22).
#
# Clone instances are fully independent real instances (NOT attached to the
# source), created from the recoverable point var.recover_time of the running
# source instance var.source_instance_id. Every required CreateCloneInstance
# input is supplied from variables, so nothing existing on the cloud side is
# referenced by the resource itself. Instance names carry the unique
# var.instance_name_prefix to avoid clashing with any existing instance.
#
# terraform test destroys the clone instance at the end of the run
# (IsolateDBInstance -> DestroyInstances, both waited to completion), so no
# residual instance remains. terraform test always destroys after every
# apply, so run "update_instance_name" (which re-applies with
# instance_name = var.instance_name_renamed to exercise the
# ModifyInstanceName update path) also tears its clone instance down.

resource "tencentcloud_tdmysql_clone_instance" "clone" {
  zone               = var.zone
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  spec_code          = var.spec_code
  disk               = var.disk
  storage_node_num   = var.storage_node_num
  source_instance_id = var.source_instance_id
  instance_name      = "${var.instance_name_prefix}-initial"
  create_version     = var.create_version
  recover_time       = var.recover_time
  instance_type      = "separate"
  instance_mode      = "normal"

  resource_tags = [
    {
      tag_key   = "created-by"
      tag_value = "tfagentflow-online-test"
    },
  ]
}
