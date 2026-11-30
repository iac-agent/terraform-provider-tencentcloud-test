# Online tests for tencentcloud_alb_load_balancer.
# `terraform test` runs these against the real cloud (no override_resource /
# mock): every assert checks values returned by CreateLoadBalancer and the
# DescribeLoadBalancerDetail read-back. All VPC, subnet and load balancer
# objects are created by this configuration and destroyed at the end of the
# run, so nothing is left behind.

run "apply_internet_load_balancer" {
  command = apply

  # --- identity returned by CreateLoadBalancer ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.id != ""
    error_message = "id should be the non-empty LoadBalancerId returned by CreateLoadBalancer"
  }

  assert {
    condition     = can(regex("^alb-", tencentcloud_alb_load_balancer.internet.id))
    error_message = "id should be an ALB cloud id starting with alb-, got: ${tencentcloud_alb_load_balancer.internet.id}"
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
    condition     = tencentcloud_alb_load_balancer.internet.address_ip_version == var.address_ip_version
    error_message = "address_ip_version should match the configured ${var.address_ip_version}, got: ${tencentcloud_alb_load_balancer.internet.address_ip_version}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.internet_address_type == "EIP"
    error_message = "internet_address_type should be EIP, got: ${tencentcloud_alb_load_balancer.internet.internet_address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "${local.name_prefix}-internet"
    error_message = "load_balancer_name should be read back from the cloud, got: ${tencentcloud_alb_load_balancer.internet.load_balancer_name}"
  }

  # --- two zone mappings, pointing at the subnets created for this run ---
  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.zone_mappings) == 2
    error_message = "zone_mappings should contain both configured zones, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.zone_mappings)}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.zone_mappings[0].zone_id == var.zone_ids[0] && tencentcloud_alb_load_balancer.internet.zone_mappings[0].subnet_id == tencentcloud_subnet.this[0].id
    error_message = "first zone mapping should match zone_ids[0] and the first subnet created for this run"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.zone_mappings[1].zone_id == var.zone_ids[1] && tencentcloud_alb_load_balancer.internet.zone_mappings[1].subnet_id == tencentcloud_subnet.this[1].id
    error_message = "second zone mapping should match zone_ids[1] and the second subnet created for this run"
  }

  # --- optional nested attributes and tags ---
  assert {
    condition     = tencentcloud_alb_load_balancer.internet.delete_protection.deletion_protection_enabled == false
    error_message = "deletion protection must stay disabled so the test can destroy the instance, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.delete_protection)}"
  }

  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.tags) == 2 && tencentcloud_alb_load_balancer.internet.tags[0].tag_value == "tf-agentflow" && tencentcloud_alb_load_balancer.internet.tags[1].tag_value == "internet"
    error_message = "both tags configured at create time should be read back, got: ${jsonencode(tencentcloud_alb_load_balancer.internet.tags)}"
  }
}

run "apply_intranet_load_balancer" {
  command = apply

  # --- identity returned by CreateLoadBalancer ---
  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id != ""
    error_message = "id should be the non-empty LoadBalancerId of the Intranet load balancer"
  }

  assert {
    condition     = can(regex("^alb-", tencentcloud_alb_load_balancer.intranet.id))
    error_message = "id should be an ALB cloud id starting with alb-, got: ${tencentcloud_alb_load_balancer.intranet.id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id != tencentcloud_alb_load_balancer.internet.id
    error_message = "the Intranet and Internet cases must create two distinct load balancers"
  }

  # --- required arguments only; no optional settings configured ---
  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet"
    error_message = "address_type should be read back as Intranet, got: ${tencentcloud_alb_load_balancer.intranet.address_type}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.vpc_id == tencentcloud_vpc.this.id
    error_message = "vpc_id should be the VPC created for this run"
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
    condition     = tencentcloud_alb_load_balancer.intranet.zone_mappings[0].subnet_id == tencentcloud_subnet.this[0].id && tencentcloud_alb_load_balancer.intranet.zone_mappings[1].subnet_id == tencentcloud_subnet.this[1].id
    error_message = "zone mappings should point at the subnets created for this run"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.delete_protection == null
    error_message = "unset delete_protection should stay null in state, got: ${jsonencode(tencentcloud_alb_load_balancer.intranet.delete_protection)}"
  }
}
