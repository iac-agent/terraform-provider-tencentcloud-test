provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Public ALB with the optional settings covered by CreateLoadBalancer and
# ModifyLoadBalancerAttributes. Mock tests never call the real cloud API.
resource "tencentcloud_alb_load_balancer" "internet" {
  address_type = "Internet"
  vpc_id       = "vpc-mock0001"

  load_balancer_billing_config = {
    charge_type = "POSTPAID_BY_HOUR"
  }

  zone_mappings = [{
    subnet_id = "subnet-mock0001"
    zone_id   = "ap-guangzhou-1"
  }]

  address_ip_version    = "IPv4"
  load_balancer_name    = "tf-mock-alb-internet"
  internet_address_type = "EIP"

  delete_protection = {
    deletion_protection_enabled = false
    reason                      = "managed by terraform"
  }

  tags = [{
    tag_key   = "environment"
    tag_value = "mocktest"
  }]
}

# Minimal private ALB: only the required create arguments, exercising the
# Intranet address type and null-valued optional nested attributes.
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
}
