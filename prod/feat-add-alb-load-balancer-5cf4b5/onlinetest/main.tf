provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Every object created by this test gets a fixed suffix so it can never
  # collide with an existing resource in the executing account.
  name_prefix = "${var.name_prefix}-tfagentflow"

  # Two zone mappings are configured from the two user-provided zone ids.
  # Subnet i lives in zone i, so the ordering of var.zone_ids and
  # var.subnet_cidrs has to match (validated below).
  zone_ids = var.zone_ids
}

data "tencentcloud_user_info" "this" {}

resource "tencentcloud_vpc" "this" {
  name       = "${local.name_prefix}-vpc"
  cidr_block = var.vpc_cidr

  tags = {
    createdBy = "tf-agentflow"
  }
}

resource "tencentcloud_subnet" "this" {
  count = 2

  availability_zone = local.zone_ids[count.index]
  vpc_id            = tencentcloud_vpc.this.id
  name              = "${local.name_prefix}-subnet-${count.index}"
  cidr_block        = var.subnet_cidrs[count.index]

  tags = {
    createdBy = "tf-agentflow"
  }
}

# Case 1: full-featured Internet-facing ALB. Exercises every optional
# attribute that is safe to set on create (no EIP binding, no deletion
# protection, no dry-run) plus tags and the ModifyLoadBalancerAttributes
# fields load_balancer_name / delete_protection.
resource "tencentcloud_alb_load_balancer" "internet" {
  address_type = var.address_type
  vpc_id       = tencentcloud_vpc.this.id

  load_balancer_billing_config = {
    charge_type = "POSTPAID_BY_HOUR"
  }

  zone_mappings = [
    for i in range(2) : {
      subnet_id = tencentcloud_subnet.this[i].id
      zone_id   = local.zone_ids[i]
    }
  ]

  address_ip_version    = var.address_ip_version
  internet_address_type = "EIP"
  load_balancer_name    = "${local.name_prefix}-internet"

  delete_protection = {
    deletion_protection_enabled = false
    reason                      = "managed by terraform"
  }

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    },
    {
      tag_key   = "case"
      tag_value = "internet"
    },
  ]
}

# Case 2: minimal Intranet ALB with only the required create arguments,
# verifying that optional nested attributes stay unset and that the resource
# is still fully destroyable without a name or protection config.
resource "tencentcloud_alb_load_balancer" "intranet" {
  address_type = "Intranet"
  vpc_id       = tencentcloud_vpc.this.id

  load_balancer_billing_config = {
    charge_type = "POSTPAID_BY_HOUR"
  }

  zone_mappings = [
    for i in range(2) : {
      subnet_id = tencentcloud_subnet.this[i].id
      zone_id   = local.zone_ids[i]
    }
  ]
}
