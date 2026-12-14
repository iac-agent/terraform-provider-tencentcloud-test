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

  # OwnerUin of the execution credentials, used as a tag value when the user
  # leaves var.owner_uin empty (a tag key can only appear once per instance, so
  # the OwnerUin is also the value used by the update run).
  owner_uin = coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)

  # ALB requires at least two availability zones when the region supports two
  # or more, and subnet i must live in zone i.
  zone_ids     = [for z in split(",", var.zone_ids) : trimspace(z)]
  subnet_cidrs = [for c in split(",", var.subnet_cidrs) : trimspace(c)]

  internet_lb_name = "${local.prefix}-internet${var.internet_name_suffix}"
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
  cidr_block        = local.subnet_cidrs[count.index]

  tags = {
    createdBy = "tf-agentflow"
  }
}

# Security groups bound to the Internet-facing load balancer through
# SetLoadBalancerSecurityGroups. Created by this configuration so the test never
# touches an existing resource, and destroyed together with everything else.
resource "tencentcloud_security_group" "primary" {
  name        = "${local.prefix}-sg"
  description = "Primary security group of the alb load balancer online test."
}

resource "tencentcloud_security_group" "extra" {
  name        = "${local.prefix}-sg2"
  description = "Extra security group bound by the alb online test update run."
}

# Case 1: Internet-facing ALB.
#
# Covers the optional create arguments (load_balancer_name,
# address_ip_version, internet_address_type, deletion_protection, tags,
# security_group_ids) and the in-place update paths:
#   * ModifyLoadBalancerAttributes      -> load_balancer_name (update run only)
#   * SetLoadBalancerSecurityGroups     -> security_group_ids (update run only)
#   * ModifyLoadBalancerModificationProtection / ModifyLoadBalancerAddressType
#     are covered at create time (protection block applied right after create)
#     and through the plan-only configuration below.
#
# Deletion protection is explicitly disabled: the instance has to be
# destroyable at the end of the run, and modification protection is kept
# disabled because it blocks deletion as well.
resource "tencentcloud_alb_load_balancer" "internet" {
  address_type = "Internet"
  vpc_id       = tencentcloud_vpc.this.id

  load_balancer_billing_config = {
    charge_type = var.charge_type
  }

  zone_mappings = [
    for i in range(2) : {
      subnet_id = tencentcloud_subnet.this[i].id
      zone_id   = local.zone_ids[i]
    }
  ]

  address_ip_version    = var.address_ip_version
  internet_address_type = var.internet_address_type
  load_balancer_name    = local.internet_lb_name

  deletion_protection = {
    deletion_protection_enabled = false
  }

  modification_protection = {
    modification_protection_enabled = false
  }

  security_group_ids = compact([
    tencentcloud_security_group.primary.id,
    var.bind_extra_security_group ? tencentcloud_security_group.extra.id : "",
  ])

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
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}

# Case 2: Intranet ALB with the required create arguments only, verifying the
# Intranet branch of CreateLoadBalancer and that the optional nested attributes
# can be omitted while the instance stays fully destroyable.
resource "tencentcloud_alb_load_balancer" "intranet" {
  address_type = "Intranet"
  vpc_id       = tencentcloud_vpc.this.id

  load_balancer_billing_config = {
    charge_type = var.charge_type
  }

  zone_mappings = [
    for i in range(2) : {
      subnet_id = tencentcloud_subnet.this[i].id
      zone_id   = local.zone_ids[i]
    }
  ]

  timeouts {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}
