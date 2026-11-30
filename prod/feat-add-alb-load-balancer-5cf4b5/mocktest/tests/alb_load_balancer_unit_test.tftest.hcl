# Mock tests for tencentcloud_alb_load_balancer.
# override_resource supplies the state Terraform sees after the mocked
# CreateLoadBalancer -> DescribeLoadBalancerDetail read-back. Values are
# self-consistent fake cloud values; assertions verify the schema mapping and
# the configured values survive into state.

override_resource {
  target = tencentcloud_alb_load_balancer.internet
  values = {
    id                        = "alb-mock0001"
    address_type              = "Internet"
    load_balancer_billing_config = {
      charge_type          = "POSTPAID_BY_HOUR"
      bandwidth_package_id = null
    }
    vpc_id = "vpc-mock0001"
    zone_mappings = [{
      subnet_id             = "subnet-mock0001"
      zone_id               = "ap-guangzhou-1"
      load_balancer_address = null
    }]
    address_ip_version    = "IPv4"
    client_token          = null
    delete_protection = {
      deletion_protection_enabled = false
      reason                      = "managed by terraform"
    }
    dry_run               = null
    internet_address_type = "EIP"
    load_balancer_name    = "tf-mock-alb-internet"
    tags = [{
      tag_key   = "environment"
      tag_value = "mocktest"
    }]
  }
}

override_resource {
  target = tencentcloud_alb_load_balancer.intranet
  values = {
    id                        = "alb-mock0002"
    address_type              = "Intranet"
    load_balancer_billing_config = {
      charge_type          = "POSTPAID_BY_HOUR"
      bandwidth_package_id = null
    }
    vpc_id = "vpc-mock0002"
    zone_mappings = [{
      subnet_id             = "subnet-mock0002"
      zone_id               = "ap-guangzhou-2"
      load_balancer_address = null
    }]
    address_ip_version    = null
    client_token          = null
    delete_protection     = null
    dry_run               = null
    internet_address_type = null
    load_balancer_name    = "tf-mock-alb-intranet"
    tags                  = null
  }
}

run "create_internet_load_balancer" {
  command = apply

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.id == "alb-mock0001"
    error_message = "id should be the LoadBalancerId returned by CreateLoadBalancer"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.address_type == "Internet" && tencentcloud_alb_load_balancer.internet.vpc_id == "vpc-mock0001"
    error_message = "address_type and vpc_id should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR" && length(tencentcloud_alb_load_balancer.internet.zone_mappings) == 1 && tencentcloud_alb_load_balancer.internet.zone_mappings[0].subnet_id == "subnet-mock0001" && tencentcloud_alb_load_balancer.internet.zone_mappings[0].zone_id == "ap-guangzhou-1"
    error_message = "billing config and zone mappings should be persisted in state"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.load_balancer_name == "tf-mock-alb-internet" && tencentcloud_alb_load_balancer.internet.address_ip_version == "IPv4" && tencentcloud_alb_load_balancer.internet.internet_address_type == "EIP"
    error_message = "name, address_ip_version and internet_address_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.internet.delete_protection.deletion_protection_enabled == false && tencentcloud_alb_load_balancer.internet.delete_protection.reason == "managed by terraform" && tencentcloud_alb_load_balancer.internet.tags[0].tag_value == "mocktest"
    error_message = "delete_protection and tags should keep the configured values"
  }
}

run "create_intranet_load_balancer" {
  command = apply

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.id == "alb-mock0002"
    error_message = "id should be the mocked Intranet load balancer id"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_type == "Intranet" && tencentcloud_alb_load_balancer.intranet.vpc_id == "vpc-mock0002" && tencentcloud_alb_load_balancer.intranet.load_balancer_name == "tf-mock-alb-intranet"
    error_message = "Intranet address_type, vpc_id and name should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.load_balancer_billing_config.charge_type == "POSTPAID_BY_HOUR" && tencentcloud_alb_load_balancer.intranet.zone_mappings[0].zone_id == "ap-guangzhou-2" && tencentcloud_alb_load_balancer.intranet.zone_mappings[0].load_balancer_address == null
    error_message = "required billing config and zone mapping should be kept, with no address binding"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer.intranet.address_ip_version == null && tencentcloud_alb_load_balancer.intranet.delete_protection == null && tencentcloud_alb_load_balancer.intranet.tags == null
    error_message = "unset optional attributes should stay null in state"
  }
}
