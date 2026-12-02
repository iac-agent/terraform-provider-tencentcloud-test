provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# DescribeSecurityPolicyCapabilities takes no business input: it returns the
# TLS protocol versions and cipher suites supported by the current region.
data "tencentcloud_alb_security_policy_capabilities" "all" {}
