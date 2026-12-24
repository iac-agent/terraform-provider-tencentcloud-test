provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# DescribeSystemSecurityPolicies has no request parameters, so a single data
# block is enough to query the ALB system security policies.
data "tencentcloud_alb_system_security_policies" "all" {}

output "policies_id" {
  value = data.tencentcloud_alb_system_security_policies.all.id
}

output "security_policies" {
  value = data.tencentcloud_alb_system_security_policies.all.security_policies
}

output "first_policy_id" {
  value = try(data.tencentcloud_alb_system_security_policies.all.security_policies[0].security_policy_id, "")
}

output "first_policy_name" {
  value = try(data.tencentcloud_alb_system_security_policies.all.security_policies[0].security_policy_name, "")
}
