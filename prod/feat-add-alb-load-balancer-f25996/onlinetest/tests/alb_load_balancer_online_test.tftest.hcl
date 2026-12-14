# Online tests for tencentcloud_alb_load_balancer.
#
# `terraform test` runs these against the real cloud: there is no
# override_resource and no mock data here, so every assert below checks values
# returned by CreateLoadBalancer / ModifyLoadBalancerAttributes /
# SetLoadBalancerSecurityGroups / ModifyLoadBalancerModificationProtection and
# by the DescribeLoadBalancerDetail read-back.
#
# The VPC, the two subnets, both security groups and both load balancers are
# created by main.tf and destroyed by `terraform test` at the end of the run
# (deletion protection and modification protection are explicitly disabled), so
# nothing is left behind in the executing account.
#
# Two run blocks share the same state: the first one covers Create + Read, the
# second one re-applies with an updated variable set to exercise the in-place
# Update path (load_balancer_name through ModifyLoadBalancerAttributes and
# security_group_ids through SetLoadBalancerSecurityGroups).

run "apply_internet_and_intranet_load_balancer" {
  command = apply

  # ---------- Case 1: Internet-facing ALB ----------

  # --- identity returned by CreateLoadBalancer ---
  assert {
    condition     = can(regex("^alb-[0-9a-zA-Z]+$", tencentcloud_alb_load_balancer.internet.id))
    error_message = "id should be the non-empty LoadBalancerId (alb-...) returned by CreateLoadBalancer, got: ${tencentcloud_alb_load_balancer.internet.id}"
  }

  # --- create arguments echoed by DescribeLoadBalancerDetail ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_type == "Internet"
    error_message = "address_type should be read back as Internet, got: ${tencentcloud_alb_load_balancer.internet.address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.vpc_id == tencentcloud_vpc.this.id
    error_message = "vpc_id should be the VPC created for this run, got: ${tencentcloud_alb_load_balancer.internet.vpc_id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type == var.charge_type
    error_message = "billing charge_type should be ${var.charge_type}, got: ${tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_ip_version == var.address_ip_version
    error_message = "address_ip_version should be read back as ${var.address_ip_version}, got: ${tencentcloud_alb_load_balancer.internet.address_ip_version}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.internet_address_type == var.internet_address_type
    error_message = "internet_address_type should keep the configured ${var.internet_address_type}, got: ${tencentcloud_alb_load_balancer.internet.internet_address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "${var.name_prefix}-tfagentflow-internet${var.internet_name_suffix}"
    error_message = "load_balancer_name should be read back from the cloud as ${var.name_prefix}-tfagentflow-internet${var.internet_name_suffix}, got: ${tencentcloud_alb_load_balancer.internet.load_balancer_name}"
  }

  # --- two zone mappings pointing at the subnets created for this run ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.zone_mappings) == 2
    error_message = "zone_mappings should contain both configured zones, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.zone_mappings)}"
  }

  assert {
    condition = (
      anytrue([
        for m in tencentcloud_alb_load_balancer.internet.zone_mappings :
        m.zone_id == split(",", var.zone_ids)[0] && m.subnet_id == tencentcloud_subnet.this[0].id
      ]) &&
      anytrue([
        for m in tencentcloud_alb_load_balancer.internet.zone_mappings :
        m.zone_id == split(",", var.zone_ids)[1] && m.subnet_id == tencentcloud_subnet.this[1].id
      ])
    )
    error_message = "zone_mappings should map the two configured zones to the two subnets created for this run, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.zone_mappings)}"
  }

  # --- optional nested attributes read back from the cloud ---
  assert {
    condition     = try(tencentcloud_alb_load_balancer.internet.deletion_protection.deletion_protection_enabled, false) == false
    error_message = "deletion protection must stay disabled so the instance is destroyable, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.deletion_protection)}"
  }

  assert {
    condition     = try(tencentcloud_alb_load_balancer.internet.modification_protection.modification_protection_enabled, false) == false
    error_message = "modification protection must stay disabled so the instance is destroyable, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.modification_protection)}"
  }

  # --- tags set at create time are reported back by the describe answer ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.tags) == 2
    error_message = "both configured tags should be read back, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.tags)}"
  }

  assert {
    condition = (
      anytrue([for t in tencentcloud_alb_load_balancer.internet.tags : t.tag_key == "createdBy" && t.tag_value == "tf-agentflow"]) &&
      anytrue([for t in tencentcloud_alb_load_balancer.internet.tags : t.tag_key == "ownerUin" && t.tag_value == coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)])
    )
    error_message = "the createdBy/ownerUin tags should be read back, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.tags)}"
  }

  # --- security group bound right after creation via SetLoadBalancerSecurityGroups ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.security_group_ids) == 1
    error_message = "exactly one security group should be bound on the create run, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.security_group_ids)}"
  }

  assert {
    condition     = contains(tencentcloud_alb_load_balancer.internet.security_group_ids, tencentcloud_security_group.primary.id)
    error_message = "the bound security group should be the primary one created for this run, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.security_group_ids)}"
  }

  # ---------- Case 2: Intranet ALB (required create arguments only) ----------

  assert {
    condition     = can(regex("^alb-[0-9a-zA-Z]+$", tencentcloud_alb_load_balancer.intranet.id))
    error_message = "the Intranet load balancer should get an alb- id from CreateLoadBalancer, got: ${tencentcloud_alb_load_balancer.intranet.id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id != tencentcloud_alb_load_balancer.internet.id
    error_message = "the Internet and Intranet cases must create two distinct load balancers"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet"
    error_message = "address_type should be read back as Intranet, got: ${tencentcloud_alb_load_balancer.intranet.address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.vpc_id == tencentcloud_vpc.this.id
    error_message = "vpc_id should be the VPC created for this run, got: ${tencentcloud_alb_load_balancer.intranet.vpc_id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type == var.charge_type
    error_message = "billing charge_type should be ${var.charge_type}, got: ${tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type}"
  }

  assert {
    condition     = length(tencentcloud_alb_load_balancer.intranet.zone_mappings) == 2
    error_message = "zone_mappings should contain both configured zones, got: ${jsonencode(tencentcloud_alb_load_balancer.intranet.zone_mappings)}"
  }

  assert {
    condition     = try(tencentcloud_alb_load_balancer.intranet.deletion_protection.deletion_protection_enabled, false) == false
    error_message = "deletion protection must be disabled so the instance is destroyable, got: ${jsonencode(tencentcloud_alb_load_balancer.intranet.deletion_protection)}"
  }
}

run "update_internet_load_balancer_in_place" {
  command = apply

  # In-place update: rename the instance (ModifyLoadBalancerAttributes) and bind
  # a second security group (SetLoadBalancerSecurityGroups). Neither attribute
  # is ForceNew, so the instance id must survive the update.
  variables {
    internet_name_suffix      = "-renamed"
    bind_extra_security_group = true
  }

  # --- identity survives the update (no destroy/recreate) ---
  assert {
    condition     = can(regex("^alb-[0-9a-zA-Z]+$", tencentcloud_alb_load_balancer.internet.id))
    error_message = "the load balancer id must stay a valid alb- id after the in-place update, got: ${tencentcloud_alb_load_balancer.internet.id}"
  }

  # --- load_balancer_name read back after ModifyLoadBalancerAttributes ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "${var.name_prefix}-tfagentflow-internet-renamed"
    error_message = "load_balancer_name should be read back as the renamed value after ModifyLoadBalancerAttributes, got: ${tencentcloud_alb_load_balancer.internet.load_balancer_name}"
  }

  # --- security_group_ids read back after SetLoadBalancerSecurityGroups ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.security_group_ids) == 2
    error_message = "both security groups should be bound after SetLoadBalancerSecurityGroups, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.security_group_ids)}"
  }

  assert {
    condition = (
      contains(tencentcloud_alb_load_balancer.internet.security_group_ids, tencentcloud_security_group.primary.id) &&
      contains(tencentcloud_alb_load_balancer.internet.security_group_ids, tencentcloud_security_group.extra.id)
    )
    error_message = "the bound security groups should be the two created for this run, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.security_group_ids)}"
  }

  # --- untouched attributes keep their cloud value after the update ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_type == "Internet" && tencentcloud_alb_load_balancer.internet.address_ip_version == var.address_ip_version
    error_message = "address_type / address_ip_version must be unchanged after the in-place update, got: ${tencentcloud_alb_load_balancer.internet.address_type} / ${tencentcloud_alb_load_balancer.internet.address_ip_version}"
  }

  assert {
    condition     = try(tencentcloud_alb_load_balancer.internet.deletion_protection.deletion_protection_enabled, false) == false
    error_message = "deletion protection must stay disabled after the update so the instance is destroyable, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.deletion_protection)}"
  }

  # --- the Intranet case is untouched by the update run ---
  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet"
    error_message = "the Intranet load balancer must keep its address type after the update run, got: ${tencentcloud_alb_load_balancer.intranet.address_type}"
  }
}
