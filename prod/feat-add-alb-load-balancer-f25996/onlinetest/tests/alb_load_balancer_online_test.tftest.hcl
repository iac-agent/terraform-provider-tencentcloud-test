# Online tests for tencentcloud_alb_load_balancer.
#
# `terraform test` runs these against the real cloud: no override_resource and
# no mock data here, every assert below checks values returned by
# CreateLoadBalancer / ModifyLoadBalancerAttributes /
# ModifyLoadBalancerModificationProtection / SetLoadBalancerSecurityGroups and
# by the DescribeLoadBalancerDetail read-back.
#
# The VPC, the two subnets, the security group and both load balancers are
# created by main.tf and destroyed by `terraform test` at the end of the run
# (deletion protection is explicitly disabled), so nothing is left behind in the
# executing account.

run "apply_internet_load_balancer" {
  command = apply

  # --- identity returned by CreateLoadBalancer ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.id != "" && tencentcloud_alb_load_balancer.internet.id != null
    error_message = "id should be the non-empty LoadBalancerId returned by CreateLoadBalancer, got: ${tencentcloud_alb_load_balancer.internet.id}"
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
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR"
    error_message = "billing charge_type should be POSTPAID_BY_HOUR, got: ${tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_ip_version == "IPv4"
    error_message = "address_ip_version should be read back as IPv4, got: ${tencentcloud_alb_load_balancer.internet.address_ip_version}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.internet_address_type == "EIP"
    error_message = "internet_address_type should keep the configured EIP, got: ${tencentcloud_alb_load_balancer.internet.internet_address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "${local.prefix}-internet"
    error_message = "load_balancer_name should be read back from the cloud as ${local.prefix}-internet, got: ${tencentcloud_alb_load_balancer.internet.load_balancer_name}"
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
        m.zone_id == local.zone_ids[0] && m.subnet_id == tencentcloud_subnet.this[0].id
      ]) &&
      anytrue([
        for m in tencentcloud_alb_load_balancer.internet.zone_mappings :
        m.zone_id == local.zone_ids[1] && m.subnet_id == tencentcloud_subnet.this[1].id
      ])
    )
    error_message = "zone_mappings should map zone_ids[0]/[1] to the two subnets created for this run, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.zone_mappings)}"
  }

  # --- optional nested attributes read back from the cloud ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.deletion_protection.deletion_protection_enabled == false
    error_message = "deletion protection must stay disabled so the instance is destroyable, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.deletion_protection)}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.modification_protection.modification_protection_enabled == false
    error_message = "modification protection must stay disabled, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.modification_protection)}"
  }

  # --- tags set at create time are reported back by the describe answer ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.tags) == 2
    error_message = "both configured tags should be read back, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.tags)}"
  }

  assert {
    condition = (
      anytrue([for t in tencentcloud_alb_load_balancer.internet.tags : t.tag_key == "createdBy" && t.tag_value == "tf-agentflow"]) &&
      anytrue([for t in tencentcloud_alb_load_balancer.internet.tags : t.tag_key == "ownerUin" && t.tag_value == local.owner_uin])
    )
    error_message = "the createdBy/ownerUin tags should be read back, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.tags)}"
  }

  # --- security groups bound right after creation via SetLoadBalancerSecurityGroups ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.security_group_ids) == 1
    error_message = "exactly one security group should be bound, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.security_group_ids)}"
  }

  assert {
    condition     = contains(tencentcloud_alb_load_balancer.internet.security_group_ids, tencentcloud_security_group.this.id)
    error_message = "the bound security group should be the one created for this run, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.security_group_ids)}"
  }
}

run "apply_intranet_load_balancer" {
  command = apply

  # --- identity returned by CreateLoadBalancer ---
  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id != "" && tencentcloud_alb_load_balancer.intranet.id != null
    error_message = "id should be the non-empty LoadBalancerId of the Intranet load balancer, got: ${tencentcloud_alb_load_balancer.intranet.id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id != tencentcloud_alb_load_balancer.internet.id
    error_message = "Internet and Intranet cases must create two distinct load balancers"
  }

  # --- required arguments only, no optional settings configured ---
  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet"
    error_message = "address_type should be read back as Intranet, got: ${tencentcloud_alb_load_balancer.intranet.address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.vpc_id == tencentcloud_vpc.this.id
    error_message = "vpc_id should be the VPC created for this run, got: ${tencentcloud_alb_load_balancer.intranet.vpc_id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR"
    error_message = "billing charge_type should be POSTPAID_BY_HOUR, got: ${tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type}"
  }

  assert {
    condition     = length(tencentcloud_alb_load_balancer.intranet.zone_mappings) == 2
    error_message = "zone_mappings should contain both configured zones, got: ${jsonencode(tencentcloud_alb_load_balancer.intranet.zone_mappings)}"
  }

  assert {
    condition = (
      anytrue([
        for m in tencentcloud_alb_load_balancer.intranet.zone_mappings :
        m.zone_id == local.zone_ids[0] && m.subnet_id == tencentcloud_subnet.this[0].id
      ]) &&
      anytrue([
        for m in tencentcloud_alb_load_balancer.intranet.zone_mappings :
        m.zone_id == local.zone_ids[1] && m.subnet_id == tencentcloud_subnet.this[1].id
      ])
    )
    error_message = "zone mappings should point at the subnets created for this run, got: ${jsonencode(tencentcloud_alb_load_balancer.intranet.zone_mappings)}"
  }

  # --- the cloud reports the default (disabled) deletion protection, which is
  # what keeps the instance destroyable at the end of the run ---
  assert {
    condition     = try(tencentcloud_alb_load_balancer.intranet.deletion_protection.deletion_protection_enabled, false) == false
    error_message = "deletion protection must be disabled so the instance is destroyable, got: ${jsonencode(tencentcloud_alb_load_balancer.intranet.deletion_protection)}"
  }
}
