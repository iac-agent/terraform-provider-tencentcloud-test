provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource under test: tencentcloud_alb_security_policy
# (ALB v20251030: CreateSecurityPolicy / DescribeSecurityPolicies /
#  ModifySecurityPolicyAttributes / DeleteSecurityPolicy, framework stack).
# Do not remove or modify the provider block above.
# ==============================================================================

resource "tencentcloud_alb_security_policy" "example" {
  security_policy_name = "tf-mock-security-policy"
  tls_versions         = ["TLSv1.2", "TLSv1.3"]
  ciphers = [
    "TLS_AES_128_GCM_SHA256",
    "ECDHE-RSA-AES128-GCM-SHA256",
  ]

  tags = [
    {
      tag_key   = "env"
      tag_value = "test"
    }
  ]
}
