provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed suffix for every object created by this test, so the configuration can
  # never collide with an existing resource of the executing account.
  suffix = "-tfagentflow"

  prefix = "${var.name_prefix}${local.suffix}"

  # OwnerUin of the execution credentials, used as a computed tag value when the
  # user leaves var.owner_uin empty (a tag key can only appear once per
  # instance, so the OwnerUin is also the value on the update run).
  owner_uin = coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)

  # ALB requires at least two availability zones when the region supports two
  # or more, and subnet i must live in zone i.
  zone_ids = var.zone_ids
}

data "tencentcloud_user_info" "this" {}

resource "tencentcloud_vpc" "this" {
  name       = "${local.prefix}-vpc"
  cidr_block = var.vpc_cidr

  tags = {
    createdBy = "tf-agentflow"
  }
}

resource "tencentcloud_subnet" "this" {
  count = 2

  availability_zone = local.zone_ids[count.index]
  vpc_id            = tencentcloud_vpc.this.id
  name              = "${local.prefix}-subnet-${count.index}"
  cidr_block        = var.subnet_cidrs[count.index]

  tags = {
    createdBy = "tf-agentflow"
  }
}

# Security group bound to the load balancer through
# SetLoadBalancerSecurityGroups. Created by this configuration so the test never
# touches an existing resource, and destroyed together with everything else.
resource "tencentcloud_security_group" "this" {
  name        = "${local.prefix}-sg"
  description = "Security group created by the agentflow online test for tencentcloud_alb_load_balancer."
}

# Case 1: Internet-facing ALB whose optional create arguments (name,
# address_ip_version, internet_address_type, delete_protection, tags) and whose
# in-place attributes are all exercised: load_balancer_name and
# delete_protection through ModifyLoadBalancerAttributes,
# modification_protection through ModifyLoadBalancerModificationProtection and
# security_group_ids through SetLoadBalancerSecurityGroups.
#
# Deletion protection is explicitly disabled (both blocks): the instance has to
# be destroyable at the end of the run.
resource "tencentcloud_alb_load_balancer" "internet" {
  address_type = "Internet"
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

  address_ip_version    = "IPv4"
  internet_address_type = "EIP"
  load_balancer_name    = "${local.prefix}-internet"

  deletion_protection = {
    deletion_protection_enabled = false
  }

  modification_protection = {
    modification_protection_enabled = false
  }

  security_group_ids = [tencentcloud_security_group.this.id]

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    },
    {
      tag_key   = "ownerUin"
      tag_value = local.owner_uin
    },
  ]

  timeouts {
    create = "15m"
    update = "15m"
    delete = "15m"
  }
}

# Case 2: Intranet ALB with the required create arguments only, verifying that
# the Intranet branch of CreateLoadBalancer works and that optional nested
# attributes stay unset while the instance is still fully destroyable.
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

  timeouts {
    create = "15m"
    update = "15m"
    delete = "15m"
  }
}
