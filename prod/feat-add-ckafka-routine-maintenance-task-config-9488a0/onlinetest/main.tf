provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for tencentcloud_ckafka_routine_maintenance_task_config
# (DescribeInstances read + ModifyRoutineMaintenanceTask write + the async
# wait DescribeTaskStatus, ckafka v20190819, framework config subtype).
#
# The state id IS the instance_id locator of the hosting CKafka instance.
# Destroying this resource only removes it from Terraform state — the routine
# maintenance task configuration lives and dies with its instance — so the
# test leaves no configuration behind.
#
# Dependencies: the VPC / subnet / CKafka instance used as the parent host are
# created by this configuration and destroyed by `terraform test` at the end of
# the run. Each of them can be replaced by an existing id through the
# dependency variables (vpc_id / subnet_id / instance_id); when a dependency id
# is provided, the matching self-created object is skipped (count = 0).

# Availability zone of the CKafka product in var.region, used for the
# self-created subnet and CKafka instance so the two always match and the test
# stays region-agnostic.
data "tencentcloud_availability_zones_by_product" "ckafka" {
  product = "ckafka"
}

locals {
  # Fixed suffix so the self-created objects can never collide with existing
  # resources of the executing account.
  instance_name = "${var.instance_name}-tfagentflow"

  # First available CKafka zone in var.region (name like ap-guangzhou-7 and its
  # numeric id used by the CKafka instance zone_id argument).
  availability_zone = data.tencentcloud_availability_zones_by_product.ckafka.zones[0].name
  zone_id           = tonumber(data.tencentcloud_availability_zones_by_product.ckafka.zones[0].id)

  # Use the supplied dependency id when present, otherwise the self-created one.
  # The network is only created when the CKafka instance itself is self-created
  # and no existing subnet was supplied for it.
  use_self_instance = trimspace(coalesce(var.instance_id, "")) == ""
  use_self_subnet   = local.use_self_instance && trimspace(coalesce(var.subnet_id, "")) == ""
  use_self_vpc      = local.use_self_subnet && trimspace(coalesce(var.vpc_id, "")) == ""

  vpc_id      = local.use_self_vpc ? one(tencentcloud_vpc.this[*].id) : var.vpc_id
  subnet_id   = local.use_self_subnet ? one(tencentcloud_subnet.this[*].id) : var.subnet_id
  instance_id = local.use_self_instance ? one(tencentcloud_ckafka_instance.this[*].id) : var.instance_id
}

# ---------------------------------------------------------------------------
# Dependencies (self-created unless an existing id is supplied).
# ---------------------------------------------------------------------------
resource "tencentcloud_vpc" "this" {
  count = local.use_self_vpc ? 1 : 0

  name       = "${var.instance_name}-tfagentflow-vpc"
  cidr_block = var.vpc_cidr
}

resource "tencentcloud_subnet" "this" {
  count = local.use_self_subnet ? 1 : 0

  name              = "${var.instance_name}-tfagentflow-subnet"
  vpc_id            = local.vpc_id
  availability_zone = local.availability_zone
  cidr_block        = var.subnet_cidr
  is_multicast      = false
}

resource "tencentcloud_ckafka_instance" "this" {
  count = local.use_self_instance ? 1 : 0

  instance_name      = local.instance_name
  zone_id            = local.zone_id
  charge_type        = "POSTPAID_BY_HOUR"
  vpc_id             = local.vpc_id
  subnet_id          = local.subnet_id
  kafka_version      = var.kafka_version
  band_width         = var.band_width
  disk_size          = var.disk_size
  disk_type          = "CLOUD_BASIC"
  partition          = var.partition
  msg_retention_time = 1300

  config {
    auto_create_topic_enable   = true
    default_num_partitions     = 3
    default_replication_factor = 3
  }
}

# ---------------------------------------------------------------------------
# Resource under test: the routine maintenance task configuration of the
# CKafka instance. instance_id is the locator (RequiresReplace); every other
# attribute is Optional and mutable, so the second run block exercises the
# Update path of ModifyRoutineMaintenanceTask without replacing the resource.
# ---------------------------------------------------------------------------
resource "tencentcloud_ckafka_routine_maintenance_task_config" "example" {
  instance_id         = local.instance_id
  maintenance_type    = var.maintenance_type
  maintenance_subtype = var.maintenance_subtype
  topic_name          = var.topic_name

  configure_threshold = var.configure_threshold
  configure_step_size = var.configure_step_size
  configure_limit     = var.configure_limit
  planned_time        = var.planned_time
  extra_config        = var.extra_config
  status              = var.status
  week                = var.week

  timeouts {
    create = "15m"
    update = "15m"
  }

  lifecycle {
    precondition {
      condition     = length(trimspace(local.instance_id)) > 0
      error_message = "instance_id must be resolvable: provide an existing CKafka instance id (dependency field instance_id) or leave it empty to let the test create one."
    }
  }
}

output "routine_maintenance_task_config_id" {
  description = "State id of the routine maintenance task configuration (equals the instance_id locator)."
  value       = tencentcloud_ckafka_routine_maintenance_task_config.example.id
}

output "ckafka_instance_id" {
  description = "Id of the CKafka instance hosting the routine maintenance task configuration."
  value       = local.instance_id
}
