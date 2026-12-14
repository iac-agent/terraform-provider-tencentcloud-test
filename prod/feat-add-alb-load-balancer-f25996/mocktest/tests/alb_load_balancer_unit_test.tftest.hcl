# Unit (mock) tests for tencentcloud_alb_load_balancer.
#
# The plan runs exercise what the provider really validates: the schema. The
# apply runs use override_resource so no cloud API is ever called; the values
# replaced into state are self-consistent fake values following the
# DescribeLoadBalancerDetail mapping (LoadBalancerId -> id, configured
# attributes keep their configured value).
#
# Required-argument negatives are verified outside Terraform test because a
# missing Required argument aborts the run block before expect_failures can
# catch it; see the neg_* entries in the stage result.

# --- schema level: the full configuration must be accepted by the provider ---
run "plan_internet_load_balancer" {
  command = plan

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_type == "Internet" && tencentcloud_alb_load_balancer.internet.vpc_id == "vpc-mock0001"
    error_message = "address_type and vpc_id must be accepted by the schema as configured"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR" && one([for z in tencentcloud_alb_load_balancer.internet.zone_mappings : z.zone_id]) == "ap-guangzhou-1" && one([for z in tencentcloud_alb_load_balancer.internet.zone_mappings : z.subnet_id]) == "subnet-mock0001"
    error_message = "the required billing config and zone mapping must keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "tf-mock-alb-internet" && tencentcloud_alb_load_balancer.internet.address_ip_version == "IPv4" && tencentcloud_alb_load_balancer.internet.internet_address_type == "EIP" && length(tencentcloud_alb_load_balancer.internet.security_group_ids) == 1
    error_message = "the optional name / address_ip_version / internet_address_type / security_group_ids must be accepted by the schema"
  }
}

# --- schema level: a minimal configuration (Required arguments only) must plan
# and must leave the unset Optional attributes null ---
run "plan_intranet_load_balancer" {
  command = plan

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet" && tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR"
    error_message = "the Intranet address type and billing config must be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.tags == null && tencentcloud_alb_load_balancer.intranet.internet_address_type == null
    error_message = "unset Optional attributes that are not Computed must stay null instead of producing an error"
  }
}

# --- apply with mocked cloud answers ---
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

    # Not configured: adopted from the cloud answer, including the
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

run "apply_internet_load_balancer" {
  command = apply

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.id == "alb-mock0001"
    error_message = "id must hold the LoadBalancerId returned by CreateLoadBalancer"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.security_group_ids == tolist(["sg-mock0001"]) && length(tencentcloud_alb_load_balancer.internet.tags) == 1
    error_message = "security_group_ids is an ordered List and tags must expose the configured tag"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.modification_protection.operator_uin == "100000000001" && tencentcloud_alb_load_balancer.internet.deletion_protection.deletion_protection_enabled == true
    error_message = "the computed operator_uin must be exposed and the configured deletion protection must be kept"
  }
}

run "apply_intranet_load_balancer" {
  command = apply

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id == "alb-mock0002" && tencentcloud_alb_load_balancer.intranet.address_type == "Intranet"
    error_message = "the minimal Intranet configuration must produce a state entry with the mocked id"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.tags == null && tencentcloud_alb_load_balancer.intranet.internet_address_type == null && length(tencentcloud_alb_load_balancer.intranet.security_group_ids) == 0
    error_message = "attributes left unset stay null / empty instead of being forced by the provider"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.modification_protection.modification_protection_enabled == true && tencentcloud_alb_load_balancer.intranet.modification_protection.reason == "mock modification protection"
    error_message = "the configured modification protection must be kept in state"
  }
}

# In-place update: load_balancer_name (ModifyLoadBalancerAttributes) and
# security_group_ids (SetLoadBalancerSecurityGroups) are mutable, so the state
# keeps the same LoadBalancerId.
run "update_internet_load_balancer" {
  command = apply

  variables {
    internet_lb_name            = "tf-mock-alb-internet-updated"
    internet_security_group_ids = ["sg-mock0002", "sg-mock0003"]
  }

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
    error_message = "load_balancer_name and security_group_ids are mutable, so the update must keep the same LoadBalancerId"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "tf-mock-alb-internet-updated" && tencentcloud_alb_load_balancer.internet.security_group_ids == tolist(["sg-mock0002", "sg-mock0003"])
    error_message = "the updated name and the ordered security group list must be reflected in state"
  }
}
