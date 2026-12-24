# Mock tests for the tencentcloud_alb_security_policy_capabilities data source
# (DescribeSecurityPolicyCapabilities, alb v20251030).
#
# Schema (authoritative):
#   Inputs          : none (request has no parameters)
#   Computed outputs: id (random token), security_policy_capabilities
#                     (list of object {ciphers: list(string), tls_version: string})
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it yields a tuple and fails with "expected
# object type, found tuple"), so the capabilities list stays empty under
# override; the schema/plan acceptance and the random-token id are asserted.

override_data {
  target = data.tencentcloud_alb_security_policy_capabilities.all
  values = {}
}

# Schema check: the data source has no required inputs, so a bare plan must
# succeed with the provider schema accepting the block.
run "plan_no_inputs" {
  command = plan
}

# Apply with override: verifies config acceptance, outputs and references resolve.
run "apply_capabilities_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.all.id != ""
    error_message = "data source id should be a non-empty random token"
  }

  assert {
    condition     = can(regex("^[a-z0-9]{8,}$", data.tencentcloud_alb_security_policy_capabilities.all.id))
    error_message = "data source id should look like a generated alphanumeric token"
  }

  assert {
    condition     = output.capabilities_id == data.tencentcloud_alb_security_policy_capabilities.all.id
    error_message = "output capabilities_id should resolve from the data source id"
  }

  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities) == 0
    error_message = "security_policy_capabilities should be an empty list when not mockable via override_data"
  }
}
