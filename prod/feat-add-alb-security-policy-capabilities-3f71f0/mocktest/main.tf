provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# DescribeSecurityPolicyCapabilities has no request parameters, so a single
# data block is enough to query the ALB security policy capabilities.
data "tencentcloud_alb_security_policy_capabilities" "all" {}

output "capabilities_id" {
  value = data.tencentcloud_alb_security_policy_capabilities.all.id
}

output "capabilities" {
  value = data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities
}
