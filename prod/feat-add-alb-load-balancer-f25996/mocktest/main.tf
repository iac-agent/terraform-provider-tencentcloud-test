provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Public ALB covering the optional settings accepted by CreateLoadBalancer
# (load_balancer_name / address_ip_version / internet_address_type /
# deletion_protection / tags / security_group_ids) and the in-place attributes
# driven by ModifyLoadBalancerAttributes (load_balancer_name,
# deletion_protection) and SetLoadBalancerSecurityGroups (security_group_ids).
# Mock tests never call the real cloud API: the values persisted after apply are
# replaced by override_resource in tests/*.tftest.hcl.
resource "tencentcloud_alb_load_balancer" "internet" {
  address_type = var.internet_address_type
  vpc_id       = "vpc-mock0001"

  load_balancer_billing_config = {
    charge_type = "POSTPAID_BY_HOUR"
  }

  zone_mappings = [{
    subnet_id = "subnet-mock0001"
    zone_id   = "ap-guangzhou-1"
  }]

  address_ip_version    = "IPv4"
  internet_address_type = "EIP"
  load_balancer_name    = var.internet_lb_name

  deletion_protection = {
    deletion_protection_enabled = true
    reason                      = "mock deletion protection"
  }

  security_group_ids = var.internet_security_group_ids

  tags = [{
    tag_key   = "environment"
    tag_value = "mocktest"
  }]

  timeouts {
    create = "15m"
    update = "15m"
    delete = "15m"
  }
}

# Private ALB: only the Required create arguments plus the modification
# protection block (applied right after creation through
# ModifyLoadBalancerModificationProtection). Every other Optional attribute is
# left unset, so the schema-level plan run proves that omitting them is
# accepted.
resource "tencentcloud_alb_load_balancer" "intranet" {
  address_type = "Intranet"
  vpc_id       = "vpc-mock0002"

  load_balancer_billing_config = {
    charge_type = "POSTPAID_BY_HOUR"
  }

  zone_mappings = [{
    subnet_id = "subnet-mock0002"
    zone_id   = "ap-guangzhou-2"
  }]

  load_balancer_name = "tf-mock-alb-intranet"

  modification_protection = {
    modification_protection_enabled = true
    reason                          = "mock modification protection"
  }
}
