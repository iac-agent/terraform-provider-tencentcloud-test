provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed unique suffix (last 6 chars of the task id) so the objects created
  # by this test can never collide with existing resources in the account.
  name_prefix = "ai-online-aiqdmt"

  # Dependency resources: an existing id filled in the 「01 执行前置」 step
  # wins, otherwise the dedicated VPC / subnets self-created below are used.
  vpc_id            = var.vpc_id != "" ? var.vpc_id : tencentcloud_vpc.this[0].id
  service_subnet_id = var.service_subnet_id != "" ? var.service_subnet_id : tencentcloud_subnet.service[0].id
  deploy_subnet_id  = var.subnet_id != "" ? var.subnet_id : tencentcloud_subnet.deploy[0].id

  instance_name = "${var.instance_name}-tfagentflow"
}

# ---------------------------------------------------------------------------
# Dependencies (all free of charge), self-created unless the user filled the
# matching id. `terraform test` destroys them at the end of the run; no
# existing resource is referenced or modified.
# ---------------------------------------------------------------------------

resource "tencentcloud_vpc" "this" {
  count = var.vpc_id == "" ? 1 : 0

  name       = "${local.name_prefix}-vpc"
  cidr_block = "10.99.0.0/16"

  tags = {
    createdBy = "tf-agentflow"
  }
}

# Subnet holding the ip addresses etcd exposes to its clients.
resource "tencentcloud_subnet" "service" {
  count = var.service_subnet_id == "" ? 1 : 0

  availability_zone = var.zone
  vpc_id            = local.vpc_id
  name              = "${local.name_prefix}-svc-subnet"
  cidr_block        = "10.99.1.0/24"

  tags = {
    createdBy = "tf-agentflow"
  }
}

# Subnet where the etcd node itself is deployed.
resource "tencentcloud_subnet" "deploy" {
  count = var.subnet_id == "" ? 1 : 0

  availability_zone = var.deploy_zone
  vpc_id            = local.vpc_id
  name              = "${local.name_prefix}-deploy-subnet"
  cidr_block        = "10.99.2.0/24"

  tags = {
    createdBy = "tf-agentflow"
  }
}

# ---------------------------------------------------------------------------
# tencentcloud_cetcd_etcd_instance (cetcd v20220325):
#   Create -> CreateEtcdInstance (+ DescribeEtcdTasks polling, + read back)
#   Read   -> DescribeEtcdInstances
#   Update -> ModifyEtcdAttribute / Enable|DisableEtcdInstanceDeletionProtection
#             (+ DescribeEtcdTasks polling, + read back)
#   Delete -> DeleteEtcdInstance (+ DescribeEtcdTasks polling)
#
# Cheapest form: a single node (size = 1), postpaid by hour, no backup /
# monitor / custom domain settings, no public exposure (the endpoint is the
# in-VPC address of the service subnet), deletion protection off so the
# instance is fully destroyed by `terraform test`. Only the Required arguments
# plus the Optional in-place-updatable arguments (description, tags,
# deletion_protection) are configured; vpc_id / service_subnet_id are
# create-only on the cloud side (ForceNew) and stay untouched by the update
# runs.
# ---------------------------------------------------------------------------

resource "tencentcloud_cetcd_etcd_instance" "example" {
  name              = local.instance_name
  vpc_id            = local.vpc_id
  service_subnet_id = local.service_subnet_id
  subnet_ids        = [local.deploy_subnet_id]
  etcd_version      = var.etcd_version
  size              = var.size

  description = var.description
  charge_type = var.charge_type

  deletion_protection = var.deletion_protection

  tags = [
    {
      key   = "createdBy"
      value = var.tag_value
    },
  ]

  timeouts {
    create = var.create_timeout
    update = "30m"
    delete = "30m"
  }
}
