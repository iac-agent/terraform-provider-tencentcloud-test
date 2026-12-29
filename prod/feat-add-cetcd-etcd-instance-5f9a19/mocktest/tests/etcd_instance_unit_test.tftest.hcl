# Mock tests for the tencentcloud_cetcd_etcd_instance resource (cetcd
# v20220325): CreateEtcdInstance write, DescribeEtcdInstances read,
# DescribeEtcdTasks completion polling.
#
# The overrides mock the DescribeEtcdInstances read-back item (id / name /
# service_subnet_id / subnet_ids / size / description / cpu / mem /
# storage_type / security_group_ids / charge_type / deletion_protection /
# status / version / endpoint) with self-invented placeholder values. The
# list-of-object computed attributes (members / tags) cannot be expressed in
# an override_resource block on Terraform 1.11 (tuple -> object conversion
# error) and are left to the mock provider's generated values; the schema
# itself is still validated because the outputs below iterate over members.
# All attribute names and types come from the resource schema (authoritative
# data).

override_resource {
  target = tencentcloud_cetcd_etcd_instance.full
  values = {
    id                  = "etcd-mock0001"
    name                = "tf-mock-etcd"
    service_subnet_id   = "subnet-mock0001"
    subnet_ids          = ["subnet-mock0002"]
    size                = 3
    description         = "created by terraform mock test"
    cpu                 = 2
    mem                 = 4
    storage_type        = "CLOUD_SSD"
    security_group_ids  = []
    charge_type         = "POSTPAID_BY_HOUR"
    deletion_protection = true
    status              = "running"
    version             = "3.5.9"
    endpoint            = "https://etcd-mock0001.etcd.tencent.com:2379"
  }
}

override_resource {
  target = tencentcloud_cetcd_etcd_instance.minimal
  values = {
    id                  = "etcd-mock0002"
    name                = "tf-mock-etcd-minimal"
    service_subnet_id   = "subnet-mock0001"
    subnet_ids          = ["subnet-mock0002"]
    size                = 1
    description         = ""
    cpu                 = 2
    mem                 = 4
    storage_type        = "CLOUD_SSD"
    security_group_ids  = []
    charge_type         = "POSTPAID_BY_HOUR"
    deletion_protection = false
    status              = "running"
    version             = "3.5.9"
    endpoint            = "https://etcd-mock0002.etcd.tencent.com:2379"
  }
}

override_resource {
  target = tencentcloud_cetcd_etcd_instance.monitored
  values = {
    id                  = "etcd-mock0003"
    name                = "tf-mock-etcd-monitored"
    service_subnet_id   = "subnet-mock0001"
    subnet_ids          = ["subnet-mock0002"]
    size                = 3
    cpu                 = 2
    mem                 = 4
    storage_type        = "CLOUD_SSD"
    security_group_ids  = ["sg-mock0001"]
    charge_type         = "PREPAID"
    deletion_protection = false
    status              = "running"
    version             = "3.5.9"
    endpoint            = "https://etcd-mock0003.etcd.tencent.com:2379"
  }
}

# Schema: Optional+Computed attributes (service_subnet_id / subnet_ids /
# size / description / cpu / mem / storage_type / tags / charge_type /
# deletion_protection) and Optional blocks (advanced_settings) may be
# omitted; only name / vpc_id / etcd_version are Required.
run "plan_minimal_required_only" {
  command = plan

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.minimal.name == "tf-mock-etcd-minimal" && tencentcloud_cetcd_etcd_instance.minimal.vpc_id == "vpc-mock0001" && tencentcloud_cetcd_etcd_instance.minimal.etcd_version == "3.5.9"
    error_message = "minimal configuration with only the Required parameters should pass the provider schema check"
  }
}

# Schema: the full parameter set, including the nested advanced_settings
# objects (security_settings / auto_compaction_settings / backup_settings),
# is accepted by the provider schema with variable-driven values.
run "plan_full_settings" {
  command = plan

  variables {
    instance_name = "tf-mock-etcd-plan"
    size          = 5
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.full.name == "tf-mock-etcd-plan" && tencentcloud_cetcd_etcd_instance.full.size == 5 && tencentcloud_cetcd_etcd_instance.full.advanced_settings.backup_settings.max_backup_count == 7
    error_message = "full configuration with advanced_settings objects should pass the provider schema check"
  }
}

# Schema: monitor_settings.prometheus_creation_param (nested Required
# attributes), charge_prepaid, security_group_ids and disk_size are accepted.
run "plan_monitored_prepaid" {
  command = plan

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.monitored.advanced_settings.monitor_settings.prometheus_creation_param.data_retention == 15 && tencentcloud_cetcd_etcd_instance.monitored.charge_prepaid.period == 1 && length(tencentcloud_cetcd_etcd_instance.monitored.security_group_ids) == 1
    error_message = "monitor_settings / charge_prepaid / security_group_ids should pass the provider schema check"
  }
}

# Apply with the mocked DescribeEtcdInstances read-back: configuration is
# accepted and outputs / references resolve.
run "create_instances" {
  command = apply

  assert {
    condition     = output.instance_ids == ["etcd-mock0001", "etcd-mock0002", "etcd-mock0003"]
    error_message = "instance_ids output should resolve all three mocked resource ids"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.full.status == "running" && tencentcloud_cetcd_etcd_instance.minimal.status == "running" && tencentcloud_cetcd_etcd_instance.monitored.status == "running"
    error_message = "status should be the mocked read-back value for every instance"
  }

  assert {
    condition     = output.full_endpoint == "https://etcd-mock0001.etcd.tencent.com:2379" && length(output.full_member_zones) == length(tencentcloud_cetcd_etcd_instance.full.members)
    error_message = "endpoint / member zones should come from the mocked read-back through outputs"
  }

  assert {
    condition     = output.name_by_id["tf-mock-etcd-minimal"] == "etcd-mock0002" && length(output.name_by_id) == 3
    error_message = "name_by_id output should map all instances"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.minimal.deletion_protection == false && tencentcloud_cetcd_etcd_instance.monitored.deletion_protection == false && tencentcloud_cetcd_etcd_instance.full.deletion_protection == true
    error_message = "deletion_protection should be the mocked read-back value for every instance"
  }
}

# Update: changing the updatable in-place attribute description is accepted
# by the provider schema and keeps the instance (id from state).
run "update_description_in_place" {
  command = apply

  variables {
    description = "updated by terraform mock test"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_instance.full.id == "etcd-mock0001" && tencentcloud_cetcd_etcd_instance.full.status == "running"
    error_message = "description update should keep the instance id (in-place update)"
  }
}
