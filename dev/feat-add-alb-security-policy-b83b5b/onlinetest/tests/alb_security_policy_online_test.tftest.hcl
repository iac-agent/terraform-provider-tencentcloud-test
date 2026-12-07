# Online tests for the tencentcloud_alb_security_policy resource
# (ALB v2025-10-30: CreateSecurityPolicy / DescribeSecurityPolicies /
#  ModifySecurityPolicyAttributes / DeleteSecurityPolicy, framework stack).
#
# No mock override: every run talks to the real cloud, so the assertions check
# the values produced by CreateSecurityPolicy / DescribeSecurityPolicies.
#
# Run layout:
#   1. create_alb_security_policy - create the policy from the injected
#      parameters and verify the state refreshed from DescribeSecurityPolicies.
#   2. update_alb_security_policy - ModifySecurityPolicyAttributes in place
#      (TLS versions + cipher suites); the id must stay the same, which proves
#      the change went through the update API and not a replacement.
#   3. replace_alb_security_policy_on_tags_change - the modify API does not
#      support tags, a tags change is declared as a replacement, so the policy
#      is recreated with a brand new id and the new tag.
#
# The security policy is not attached to any listener, so terraform test
# teardown destroys it completely: the case leaves no residue.

run "create_alb_security_policy" {
  command = apply

  # id comes from CreateSecurityPolicy: documented format is "tls-" followed
  # by 8 alphanumeric characters.
  assert {
    condition     = can(regex("^tls-[0-9a-zA-Z]{8}$", tencentcloud_alb_security_policy.example.id))
    error_message = "id should be the SecurityPolicyId in the tls-<8 alphanumeric> format, got: ${tencentcloud_alb_security_policy.example.id}"
  }

  # The configured name must be echoed back by DescribeSecurityPolicies.
  assert {
    condition     = tencentcloud_alb_security_policy.example.security_policy_name == var.security_policy_name
    error_message = "security_policy_name should be ${var.security_policy_name}, got: ${tencentcloud_alb_security_policy.example.security_policy_name}"
  }

  # tls_versions is a set: compare by membership, not by order.
  assert {
    condition = length(tencentcloud_alb_security_policy.example.tls_versions) == length(var.tls_versions) && alltrue([
      for v in var.tls_versions : contains(tencentcloud_alb_security_policy.example.tls_versions, v)
    ])
    error_message = "tls_versions should match the configured ${jsonencode(var.tls_versions)}, got: ${jsonencode(tencentcloud_alb_security_policy.example.tls_versions)}"
  }

  # Every configured cipher suite must be reported back by the cloud.
  assert {
    condition = alltrue([
      for c in var.ciphers : contains(tencentcloud_alb_security_policy.example.ciphers, c)
    ])
    error_message = "every configured cipher suite should appear in the refreshed ciphers, configured: ${jsonencode(var.ciphers)}, got: ${jsonencode(tencentcloud_alb_security_policy.example.ciphers)}"
  }

  # The configured tag must be attached to the created policy.
  assert {
    condition = length([for t in tencentcloud_alb_security_policy.example.tags : t if t.tag_key == var.tag_key && t.tag_value == var.tag_value]) == 1
    error_message = "tags should contain ${var.tag_key}=${var.tag_value}, got: ${jsonencode(tencentcloud_alb_security_policy.example.tags)}"
  }
}

run "update_alb_security_policy" {
  command = apply

  # TLSv1.3 only, with one TLSv1.3 exclusive suite: a documented valid
  # combination (the remaining TLSv1.3 suites are completed by the system).
  variables {
    tls_versions = ["TLSv1.3"]
    ciphers      = ["TLS_AES_128_GCM_SHA256"]
  }

  # Same id => ModifySecurityPolicyAttributes was used, the policy was not
  # recreated (the tags block is unchanged in this run).
  assert {
    condition     = tencentcloud_alb_security_policy.example.id == run.create_alb_security_policy.resource_id
    error_message = "id should be preserved by an in-place update, got ${tencentcloud_alb_security_policy.example.id} instead of ${run.create_alb_security_policy.resource_id}"
  }

  assert {
    condition = length(tencentcloud_alb_security_policy.example.tls_versions) == 1 && contains(tencentcloud_alb_security_policy.example.tls_versions, "TLSv1.3")
    error_message = "tls_versions should be updated to [TLSv1.3], got: ${jsonencode(tencentcloud_alb_security_policy.example.tls_versions)}"
  }

  assert {
    condition     = contains(tencentcloud_alb_security_policy.example.ciphers, "TLS_AES_128_GCM_SHA256")
    error_message = "ciphers should contain the updated TLS_AES_128_GCM_SHA256, got: ${jsonencode(tencentcloud_alb_security_policy.example.ciphers)}"
  }

  # Name and tags are untouched by this run and must survive the update.
  assert {
    condition     = tencentcloud_alb_security_policy.example.security_policy_name == var.security_policy_name
    error_message = "security_policy_name should stay ${var.security_policy_name} after the in-place update, got: ${tencentcloud_alb_security_policy.example.security_policy_name}"
  }

  assert {
    condition = length([for t in tencentcloud_alb_security_policy.example.tags : t if t.tag_key == var.tag_key && t.tag_value == var.tag_value]) == 1
    error_message = "tags should still contain ${var.tag_key}=${var.tag_value} after the in-place update, got: ${jsonencode(tencentcloud_alb_security_policy.example.tags)}"
  }
}

run "replace_alb_security_policy_on_tags_change" {
  command = apply

  # TLS versions / ciphers are kept identical to the previous run so that the
  # only planned change is the tag value.
  variables {
    tls_versions = ["TLSv1.3"]
    ciphers      = ["TLS_AES_128_GCM_SHA256"]
    tag_value    = "${var.tag_value}-v2"
  }

  # The modify API does not support tags: the tag change forces a replacement,
  # therefore the new policy carries a brand new id.
  assert {
    condition     = can(regex("^tls-[0-9a-zA-Z]{8}$", tencentcloud_alb_security_policy.example.id))
    error_message = "the recreated policy should still have a tls-<8 alphanumeric> id, got: ${tencentcloud_alb_security_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_security_policy.example.id != run.create_alb_security_policy.resource_id
    error_message = "a tags change should recreate the policy with a new id, but the id is still ${tencentcloud_alb_security_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_security_policy.example.security_policy_name == var.security_policy_name
    error_message = "security_policy_name should stay ${var.security_policy_name} after the replacement, got: ${tencentcloud_alb_security_policy.example.security_policy_name}"
  }

  assert {
    condition = length([for t in tencentcloud_alb_security_policy.example.tags : t if t.tag_key == var.tag_key && t.tag_value == "${var.tag_value}-v2"]) == 1
    error_message = "tags should contain ${var.tag_key}=${var.tag_value}-v2 after the replacement, got: ${jsonencode(tencentcloud_alb_security_policy.example.tags)}"
  }
}
