provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online tests for the tencentcloud_alb_security_policy_capabilities data source
# (DescribeSecurityPolicyCapabilities, alb v2025-10-30).
#
# The API is a read-only query with no request parameters and no cloud-side
# side effects, so the configuration creates nothing and `terraform test`
# leaves no residue behind. Every assert below checks values returned by the
# real DescribeSecurityPolicyCapabilities response.
data "tencentcloud_alb_security_policy_capabilities" "this" {}

output "capabilities_id" {
  description = "Provider-minted random token id of the data source state."
  value       = data.tencentcloud_alb_security_policy_capabilities.this.id
}

output "capability_count" {
  description = "Number of TLS versions returned by DescribeSecurityPolicyCapabilities."
  value       = length(data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities)
}

output "tls_versions" {
  description = "Sorted list of TLS versions supported in the current region, as returned by the cloud API."
  value = sort([
    for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
    item.tls_version
  ])
}
