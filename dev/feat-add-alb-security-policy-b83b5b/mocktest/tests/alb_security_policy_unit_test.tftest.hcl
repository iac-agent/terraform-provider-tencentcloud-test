# Mock tests for the tencentcloud_alb_security_policy resource (ALB
# v20251030, framework stack).
#
# The resource id is the SecurityPolicyId returned by CreateSecurityPolicy
# (tls- followed by 8 alphanumeric characters). DescribeSecurityPolicies is
# the read/refresh call that owns security_policy_name, tls_versions, ciphers
# and tags, so override_resource supplies the state Terraform would see after
# that refresh; the assertions check the identity plus the values the provider
# is expected to keep in state.

override_resource {
  target = tencentcloud_alb_security_policy.example
  values = {
    id                   = "tls-mock1234"
    security_policy_name = "tf-mock-security-policy"
    tls_versions         = ["TLSv1.2", "TLSv1.3"]
    ciphers              = ["TLS_AES_128_GCM_SHA256", "ECDHE-RSA-AES128-GCM-SHA256"]
    tags = [
      {
        tag_key   = "env"
        tag_value = "test"
      }
    ]
  }
}

# Plan-only run: exercises the schema (required tls_versions / ciphers sets,
# optional security_policy_name and tags) without reaching the apply override.
run "plan_alb_security_policy" {
  command = plan

  assert {
    condition     = tencentcloud_alb_security_policy.example.security_policy_name == "tf-mock-security-policy"
    error_message = "planned security_policy_name should be tf-mock-security-policy"
  }

  assert {
    condition     = length(tencentcloud_alb_security_policy.example.tls_versions) == 2 && contains(tencentcloud_alb_security_policy.example.tls_versions, "TLSv1.3")
    error_message = "planned tls_versions should contain TLSv1.2 and TLSv1.3"
  }

  assert {
    condition     = length(tencentcloud_alb_security_policy.example.ciphers) == 2 && contains(tencentcloud_alb_security_policy.example.ciphers, "TLS_AES_128_GCM_SHA256")
    error_message = "planned ciphers should keep the two configured cipher suites"
  }

  # tags is a set (SetNestedAttribute), so elements are matched by value
  # instead of index.
  assert {
    condition     = length(tencentcloud_alb_security_policy.example.tags) == 1 && contains([for t in tencentcloud_alb_security_policy.example.tags : "${t.tag_key}=${t.tag_value}"], "env=test")
    error_message = "planned tags should keep the configured env=test tag"
  }
}

# Apply run: the mocked CreateSecurityPolicy answer must land in state with the
# tls-/8-character id format documented for SecurityPolicyId.
run "create_alb_security_policy" {
  command = apply

  assert {
    condition     = tencentcloud_alb_security_policy.example.id == "tls-mock1234"
    error_message = "id should be the SecurityPolicyId tls-mock1234 returned by CreateSecurityPolicy"
  }

  assert {
    condition     = can(regex("^tls-[a-z0-9]{8}$", tencentcloud_alb_security_policy.example.id))
    error_message = "id should follow the documented tls-<8 alphanumeric> format"
  }

  assert {
    condition     = tencentcloud_alb_security_policy.example.security_policy_name == "tf-mock-security-policy"
    error_message = "security_policy_name should be refreshed from DescribeSecurityPolicies"
  }

  assert {
    condition     = length(tencentcloud_alb_security_policy.example.tls_versions) == 2 && contains(tencentcloud_alb_security_policy.example.tls_versions, "TLSv1.2") && contains(tencentcloud_alb_security_policy.example.tls_versions, "TLSv1.3")
    error_message = "tls_versions should keep the configured TLSv1.2/TLSv1.3"
  }

  assert {
    condition     = length(tencentcloud_alb_security_policy.example.ciphers) == 2 && contains(tencentcloud_alb_security_policy.example.ciphers, "ECDHE-RSA-AES128-GCM-SHA256")
    error_message = "ciphers should keep the configured ECDHE-RSA-AES128-GCM-SHA256 together with the TLSv1.3 suite"
  }

  assert {
    condition     = length(tencentcloud_alb_security_policy.example.tags) == 1 && contains([for t in tencentcloud_alb_security_policy.example.tags : "${t.tag_key}=${t.tag_value}"], "env=test")
    error_message = "tags should keep the configured env=test tag after apply"
  }
}
