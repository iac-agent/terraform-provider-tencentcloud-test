provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource under test: tencentcloud_alb_security_policy
# (ALB v2025-10-30: CreateSecurityPolicy / DescribeSecurityPolicies /
#  ModifySecurityPolicyAttributes / DeleteSecurityPolicy, framework stack).
#
# Only this new security policy is created by the case; no existing cloud
# resource is referenced. The policy is not attached to any listener, so it is
# freely deletable and terraform test teardown removes it completely.
# ==============================================================================

resource "tencentcloud_alb_security_policy" "example" {
  security_policy_name = var.security_policy_name
  tls_versions         = var.tls_versions
  ciphers              = var.ciphers

  # tags are handled by ModifySecurityPolicyAttributes-free semantics: a tags
  # change forces a replacement (setplanmodifier.RequiresReplace), therefore the
  # update run of the online test must keep this block untouched.
  tags = [
    {
      tag_key   = var.tag_key
      tag_value = var.tag_value
    }
  ]
}

# Exposed so the online test runs can compare the id across applies
# (run.<name>.resource_id) and prove whether the policy was updated in place
# or recreated.
output "resource_id" {
  value = tencentcloud_alb_security_policy.example.id
}
