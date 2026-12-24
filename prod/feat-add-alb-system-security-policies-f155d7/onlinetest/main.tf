provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online tests for the tencentcloud_alb_system_security_policies data source
# (DescribeSystemSecurityPolicies, alb v2025-10-30).
#
# The API is a read-only list query with no request parameters and no cloud-side
# side effects, so the configuration creates nothing and `terraform test`
# leaves no residue behind. Every assert below checks values returned by the
# real DescribeSystemSecurityPolicies response.
data "tencentcloud_alb_system_security_policies" "all" {}

output "policies_id" {
  description = "Provider-minted random token id of the data source state."
  value       = data.tencentcloud_alb_system_security_policies.all.id
}

output "policy_count" {
  description = "Number of ALB system security policies returned by the cloud API."
  value       = length(data.tencentcloud_alb_system_security_policies.all.security_policies)
}

output "policy_ids" {
  description = "Sorted list of security policy ids returned by the cloud API."
  value = sort([
    for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
    item.security_policy_id
  ])
}
