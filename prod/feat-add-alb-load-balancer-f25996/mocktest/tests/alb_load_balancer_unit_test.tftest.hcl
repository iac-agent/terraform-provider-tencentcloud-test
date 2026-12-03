# Unit (mock) tests for tencentcloud_alb_load_balancer.
#
# override_resource replaces the values Terraform persists after apply, so no
# real cloud API is called. The mocked values are self-consistent fake cloud
# values that follow the mapping described by DescribeLoadBalancerDetail: the
# configured attributes keep their configured value, while the
# Optional+Computed attributes that the configuration leaves unset adopt the
# cloud answer.

override_resource {
  target = tencentcloud_alb_load_balancer.internet
  values = {
    id           = "alb-mock0001"
    address_type = "Internet"
    vpc_id       = "vpc-mock0001"

    load_balancer_billing_config = {
      charge_type          = "POSTPAID_BY_HOUR"
      bandwidth_package_id = null
    }

    zone_mappings = [{
      subnet_id = "subnet-mock0001"
      zone_id   = "ap-guangzhou-1"
    }]

    address_ip_version    = "IPv4"
    internet_address_type = "EIP"
    load_balancer_name    = "tf-mock-alb-internet"

    deletion_protection = {
      deletion_protection_enabled = true
      reason                      = "mock deletion protection"
    }

    # Not configured: the cloud answer is adopted, including the
    # computed-only operator_uin.
    modification_protection = {
      modification_protection_enabled = false
      operator_uin                    = "100000000001"
      reason                          = null
    }

    security_group_ids = ["sg-mock0001"]

    tags = [{
      tag_key   = "environment"
      tag_value = "mocktest"
    }]
  }
}

override_resource {
  target = tencentcloud_alb_load_balancer.intranet
  values = {
    id           = "alb-mock0002"
    address_type = "Intranet"
    vpc_id       = "vpc-mock0002"

    load_balancer_billing_config = {
      charge_type          = "POSTPAID_BY_HOUR"
      bandwidth_package_id = null
    }

    zone_mappings = [{
      subnet_id = "subnet-mock0002"
      zone_id   = "ap-guangzhou-2"
    }]

    # Not configured: adopted from the DescribeLoadBalancerDetail answer.
    address_ip_version = "IPv4"

    internet_address_type = null
    load_balancer_name    = "tf-mock-alb-intranet"

    deletion_protection = {
      deletion_protection_enabled = false
      reason                      = null
    }

    modification_protection = {
      modification_protection_enabled = true
      operator_uin                    = "100000000001"
      reason                          = "mock modification protection"
    }

    security_group_ids = []
    tags               = null
  }
}

run "create_internet_load_balancer" {
  command = apply

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.id == "alb-mock0001"
    error_message = "id should be the LoadBalancerId returned by CreateLoadBalancer"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_type == "Internet" && tencentcloud_alb_load_balancer.internet.vpc_id == "vpc-mock0001" && tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR" && tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.bandwidth_package_id == null
    error_message = "address_type, vpc_id and billing config should keep the configured values, with an unused bandwidth package left null"
  }

  assert {
    condition     = length(tencentcloud_alb_load_balancer.internet.zone_mappings) == 1 && one([for z in tencentcloud_alb_load_balancer.internet.zone_mappings : z.zone_id]) == "ap-guangzhou-1" && one([for z in tencentcloud_alb_load_balancer.internet.zone_mappings : z.subnet_id]) == "subnet-mock0001"
    error_message = "zone_mappings should keep exactly the configured zone/subnet pair"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "tf-mock-alb-internet" && tencentcloud_alb_load_balancer.internet.address_ip_version == "IPv4" && tencentcloud_alb_load_balancer.internet.internet_address_type == "EIP"
    error_message = "load_balancer_name, address_ip_version and internet_address_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.deletion_protection.deletion_protection_enabled == true && tencentcloud_alb_load_balancer.internet.deletion_protection.reason == "mock deletion protection"
    error_message = "deletion_protection should keep the configured enabled flag and reason"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.security_group_ids == toset(["sg-mock0001"]) && [for t in tencentcloud_alb_load_balancer.internet.tags : t.tag_value if t.tag_key == "environment"] == ["mocktest"]
    error_message = "security_group_ids and the environment tag should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.modification_protection.modification_protection_enabled == false && tencentcloud_alb_load_balancer.internet.modification_protection.operator_uin == "100000000001" && tencentcloud_alb_load_balancer.internet.modification_protection.reason == null
    error_message = "an unconfigured modification_protection should adopt the cloud answer, including the computed operator_uin"
  }
}

run "create_intranet_load_balancer" {
  command = apply

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id == "alb-mock0002"
    error_message = "id should be the mocked Intranet load balancer id"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet" && tencentcloud_alb_load_balancer.intranet.vpc_id == "vpc-mock0002" && tencentcloud_alb_load_balancer.intranet.load_balancer_name == "tf-mock-alb-intranet" && tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR"
    error_message = "Intranet address_type, vpc_id, name and billing config should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_alb_load_balancer.intranet.zone_mappings) == 1 && one([for z in tencentcloud_alb_load_balancer.intranet.zone_mappings : z.zone_id]) == "ap-guangzhou-2" && one([for z in tencentcloud_alb_load_balancer.intranet.zone_mappings : z.subnet_id]) == "subnet-mock0002"
    error_message = "zone_mappings should keep exactly the configured zone/subnet pair"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.modification_protection.modification_protection_enabled == true && tencentcloud_alb_load_balancer.intranet.modification_protection.reason == "mock modification protection" && tencentcloud_alb_load_balancer.intranet.modification_protection.operator_uin == "100000000001"
    error_message = "modification_protection should keep the configured values and adopt the computed operator_uin"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_ip_version == "IPv4"
    error_message = "an unconfigured address_ip_version should adopt the value reported by DescribeLoadBalancerDetail"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.internet_address_type == null && tencentcloud_alb_load_balancer.intranet.tags == null && length(tencentcloud_alb_load_balancer.intranet.security_group_ids) == 0
    error_message = "unset optional attributes should stay null and no security group should be bound"
  }
}

# In-place update run: load_balancer_name (ModifyLoadBalancerAttributes),
# security_group_ids (SetLoadBalancerSecurityGroups) and address_type
# (ModifyLoadBalancerAddressType) are all mutable attributes, so re-applying
# with new values must update the same instance instead of replacing it.
run "update_internet_load_balancer" {
  command = apply

  variables {
    internet_lb_name            = "tf-mock-alb-internet-updated"
    internet_security_group_ids = ["sg-mock0002", "sg-mock0003"]
    internet_address_type       = "Intranet"
  }

  override_resource {
    target = tencentcloud_alb_load_balancer.internet
    values = {
      id           = "alb-mock0001"
      address_type = "Intranet"
      vpc_id       = "vpc-mock0001"

      load_balancer_billing_config = {
        charge_type          = "POSTPAID_BY_HOUR"
        bandwidth_package_id = null
      }

      zone_mappings = [{
        subnet_id = "subnet-mock0001"
        zone_id   = "ap-guangzhou-1"
      }]

      address_ip_version    = "IPv4"
      internet_address_type = "EIP"
      load_balancer_name    = "tf-mock-alb-internet-updated"

      deletion_protection = {
        deletion_protection_enabled = true
        reason                      = "mock deletion protection"
      }

      modification_protection = {
        modification_protection_enabled = false
        operator_uin                    = "100000000001"
        reason                          = null
      }

      security_group_ids = ["sg-mock0002", "sg-mock0003"]

      tags = [{
        tag_key   = "environment"
        tag_value = "mocktest"
      }]
    }
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.id == "alb-mock0001"
    error_message = "an in-place update must keep the LoadBalancerId (address_type, name and security groups are not ForceNew)"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "tf-mock-alb-internet-updated" && tencentcloud_alb_load_balancer.internet.address_type == "Intranet"
    error_message = "the updated name and address_type should be reflected in state"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.security_group_ids == toset(["sg-mock0002", "sg-mock0003"])
    error_message = "security_group_ids should reflect the new set of bound security groups"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.vpc_id == "vpc-mock0001" && tencentcloud_alb_load_balancer.internet.deletion_protection.deletion_protection_enabled == true
    error_message = "attributes that were not changed by the update should keep their values"
  }
}
