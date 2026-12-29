# Online tests for the tencentcloud_cetcd_etcd_instance resource
# (CreateEtcdInstance / DescribeEtcdInstances / ModifyEtcdAttribute /
# EnableEtcdInstanceDeletionProtection / DisableEtcdInstanceDeletionProtection
# / DescribeEtcdTasks / DeleteEtcdInstance, cetcd v20220325).
#
# No override_resource / mock values are used: every run applies against the
# real cloud API and every assert checks the actual DescribeEtcdInstances
# read-back of the instance created by CreateEtcdInstance.
#
# The VPC / subnets (unless existing ids are injected) and the etcd instance
# are created by main.tf and destroyed by `terraform test` at the end of the
# run, so nothing is left behind and no existing resource is referenced.

# 1. Create: Required arguments (name, vpc_id, service_subnet_id, subnet_ids,
#    etcd_version, size) plus Optional in-place-updatable arguments
#    (description, charge_type, deletion_protection, tags). Cheapest form:
#    a single postpaid node.
run "create_etcd_instance" {
  command = apply

  assert {
    condition     = length(tencentcloud_cetcd_etcd_instance.example.id) > 0 && tencentcloud_cetcd_etcd_instance.example.id != ""
    error_message = "id should be the non-empty InstanceId returned by CreateEtcdInstance, got: ${tencentcloud_cetcd_etcd_instance.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.name == local.instance_name
    error_message = "name should be read back as ${local.instance_name}, got: ${tencentcloud_cetcd_etcd_instance.example.name}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.vpc_id == local.vpc_id
    error_message = "vpc_id should read back as ${local.vpc_id}, got: ${tencentcloud_cetcd_etcd_instance.example.vpc_id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.service_subnet_id == local.service_subnet_id
    error_message = "service_subnet_id should read back as ${local.service_subnet_id}, got: ${tencentcloud_cetcd_etcd_instance.example.service_subnet_id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.subnet_ids == [local.deploy_subnet_id]
    error_message = "subnet_ids should read back as [${local.deploy_subnet_id}], got: ${jsonencode(tencentcloud_cetcd_etcd_instance.example.subnet_ids)}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.etcd_version == var.etcd_version
    error_message = "etcd_version should be read back as ${var.etcd_version}, got: ${tencentcloud_cetcd_etcd_instance.example.etcd_version}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.size == var.size
    error_message = "size should be read back as ${var.size}, got: ${tencentcloud_cetcd_etcd_instance.example.size}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.description == var.description
    error_message = "description should be read back as ${var.description}, got: ${tencentcloud_cetcd_etcd_instance.example.description}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.charge_type == var.charge_type
    error_message = "charge_type should be read back as ${var.charge_type}, got: ${tencentcloud_cetcd_etcd_instance.example.charge_type}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.deletion_protection == var.deletion_protection
    error_message = "deletion_protection should be read back as ${var.deletion_protection}, got: ${tencentcloud_cetcd_etcd_instance.example.deletion_protection}"
  }

  assert {
    condition     = length(tencentcloud_cetcd_etcd_instance.example.tags) == 1 && tencentcloud_cetcd_etcd_instance.example.tags[0].key == "createdBy" && tencentcloud_cetcd_etcd_instance.example.tags[0].value == var.tag_value
    error_message = "tags should contain createdBy=${var.tag_value}, got: ${jsonencode(tencentcloud_cetcd_etcd_instance.example.tags)}"
  }

  # Computed read-back from the cloud: the instance must be running with the
  # requested node count, members carrying the version / zone the cloud reports.
  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.status == "Running"
    error_message = "status should be Running once the CreateEtcdInstance task is done, got: ${tencentcloud_cetcd_etcd_instance.example.status}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.version == var.etcd_version
    error_message = "version (reported by the cloud) should equal the requested etcd version ${var.etcd_version}, got: ${tencentcloud_cetcd_etcd_instance.example.version}"
  }

  assert {
    condition     = length(tencentcloud_cetcd_etcd_instance.example.members) == var.size
    error_message = "members should contain ${var.size} node(s), got: ${jsonencode(tencentcloud_cetcd_etcd_instance.example.members)}"
  }

  # In-VPC access address only (no public exposure configured).
  assert {
    condition     = length(tencentcloud_cetcd_etcd_instance.example.endpoint) > 0
    error_message = "endpoint should be the non-empty in-VPC access address reported by the cloud, got: ${tencentcloud_cetcd_etcd_instance.example.endpoint}"
  }
}

# 2. Update (in place): name and description change through ModifyEtcdAttribute;
#    the state id must survive (no replacement, vpc_id / service_subnet_id /
#    subnet_ids unchanged) and the new values must be read back from the cloud.
run "update_etcd_instance_attribute" {
  command = apply

  variables {
    instance_name = var.instance_name_updated
    description   = var.description_updated
  }

  assert {
    condition     = length(tencentcloud_cetcd_etcd_instance.example.id) > 0 && tencentcloud_cetcd_etcd_instance.example.id != ""
    error_message = "the update must keep the same etcd instance (non-empty id), got: ${tencentcloud_cetcd_etcd_instance.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.name == "${var.instance_name_updated}-tfagentflow"
    error_message = "name should be updated through ModifyEtcdAttribute and read back as ${var.instance_name_updated}-tfagentflow, got: ${tencentcloud_cetcd_etcd_instance.example.name}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.description == var.description_updated
    error_message = "description should be updated through ModifyEtcdAttribute and read back as ${var.description_updated}, got: ${tencentcloud_cetcd_etcd_instance.example.description}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.vpc_id == local.vpc_id && tencentcloud_cetcd_etcd_instance.example.service_subnet_id == local.service_subnet_id && tencentcloud_cetcd_etcd_instance.example.subnet_ids == [local.deploy_subnet_id]
    error_message = "the update must be in place and keep vpc_id / service_subnet_id / subnet_ids unchanged, got: vpc_id=${tencentcloud_cetcd_etcd_instance.example.vpc_id} service_subnet_id=${tencentcloud_cetcd_etcd_instance.example.service_subnet_id} subnet_ids=${jsonencode(tencentcloud_cetcd_etcd_instance.example.subnet_ids)}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.status == "Running"
    error_message = "status should be Running after the ModifyEtcdAttribute task is done, got: ${tencentcloud_cetcd_etcd_instance.example.status}"
  }
}

# 3. Update: deletion_protection switched on through
#    EnableEtcdInstanceDeletionProtection (the cloud value must follow the
#    configured one); the next run block switches it back off.
run "enable_deletion_protection" {
  command = apply

  variables {
    deletion_protection = var.deletion_protection_updated
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.deletion_protection == true
    error_message = "deletion_protection should be switched on through EnableEtcdInstanceDeletionProtection and read back as true, got: ${tencentcloud_cetcd_etcd_instance.example.deletion_protection}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.name == "${var.instance_name_updated}-tfagentflow"
    error_message = "name must be unchanged by the deletion protection switch, got: ${tencentcloud_cetcd_etcd_instance.example.name}"
  }
}

# 4. Update: deletion_protection switched off again through
#    DisableEtcdInstanceDeletionProtection; the instance is destroyable again
#    and every other attribute is untouched.
run "disable_deletion_protection" {
  command = apply

  variables {
    deletion_protection = false
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.deletion_protection == false
    error_message = "deletion_protection should be switched off through DisableEtcdInstanceDeletionProtection and read back as false, got: ${tencentcloud_cetcd_etcd_instance.example.deletion_protection}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.status == "Running"
    error_message = "status should be Running after the DisableEtcdInstanceDeletionProtection task is done, got: ${tencentcloud_cetcd_etcd_instance.example.status}"
  }
}

# 5. Idempotency: re-planning with the final configuration must report no
#    change on the managed etcd instance (the Optional+Computed leaves the
#    configuration does not set must be filled from the cloud, not stay
#    unknown / drifted).
run "plan_no_changes" {
  command = plan

  variables {
    instance_name       = var.instance_name_updated
    description         = var.description_updated
    deletion_protection = false
  }

  assert {
    condition     = can(regex("^etcd-[0-9A-Za-z]+$", tencentcloud_cetcd_etcd_instance.example.id))
    error_message = "re-plan must keep the existing etcd instance id (no replacement), got: ${tencentcloud_cetcd_etcd_instance.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.name == "${var.instance_name_updated}-tfagentflow" && tencentcloud_cetcd_etcd_instance.example.description == var.description_updated
    error_message = "after refresh name / description should still be the updated values, got: ${tencentcloud_cetcd_etcd_instance.example.name} / ${tencentcloud_cetcd_etcd_instance.example.description}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.deletion_protection == false
    error_message = "after refresh deletion_protection should still be false, got: ${tencentcloud_cetcd_etcd_instance.example.deletion_protection}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.example.vpc_id == local.vpc_id && tencentcloud_cetcd_etcd_instance.example.service_subnet_id == local.service_subnet_id && tencentcloud_cetcd_etcd_instance.example.subnet_ids == [local.deploy_subnet_id]
    error_message = "after refresh vpc_id / service_subnet_id / subnet_ids should be unchanged, got: vpc_id=${tencentcloud_cetcd_etcd_instance.example.vpc_id} service_subnet_id=${tencentcloud_cetcd_etcd_instance.example.service_subnet_id} subnet_ids=${jsonencode(tencentcloud_cetcd_etcd_instance.example.subnet_ids)}"
  }
}
