# Mock tests for the tencentcloud_alb_system_security_policies data source
# (DescribeSystemSecurityPolicies, alb v20251030).
#
# Schema (authoritative resource data):
#   Inputs  : none (the request has no parameters; the data source exposes no
#             configurable arguments at all)
#   Computed: id                string  (random token from fwHelper.BuildToken())
#             security_policies list of object {
#               ciphers              list(string)
#               create_time          string
#               security_policy_id   string
#               security_policy_name string
#               status               string
#               tls_versions         list(string)
#               tags                 list(object { tag_key string, tag_value string })
#             }
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it yields a tuple and fails with "expected object type,
# found tuple", and function calls such as tolist() are not allowed in override
# values), so security_policies is not mocked explicitly and stays an empty
# list under override. The schema/plan acceptance (no configurable arguments)
# and the generated id output/reference resolution are asserted here; the
# security_policies element mapping is covered by the provider's Go unit tests.

override_data {
  target = data.tencentcloud_alb_system_security_policies.all
  values = {
    id = "mock-system-security-policies-token"
  }
}

# Schema check: the data source takes no arguments at all, so a bare plan must
# succeed against the provider schema.
run "plan_no_inputs" {
  command = plan
}

# Apply with override: verifies the configuration is accepted by the provider,
# the computed id is exposed and the outputs / references resolve.
run "apply_system_security_policies_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_system_security_policies.all.id != ""
    error_message = "data source id should be a non-empty token"
  }

  assert {
    condition     = data.tencentcloud_alb_system_security_policies.all.id == "mock-system-security-policies-token"
    error_message = "data source id should be the mocked token under override_data"
  }

  assert {
    condition     = output.policies_id == data.tencentcloud_alb_system_security_policies.all.id
    error_message = "output policies_id should resolve from the data source id"
  }

  assert {
    condition     = length(data.tencentcloud_alb_system_security_policies.all.security_policies) == 0
    error_message = "security_policies should be an empty list under override_data (list-of-object not mockable)"
  }

  assert {
    condition     = output.first_policy_id == "" && output.first_policy_name == ""
    error_message = "outputs referencing a non-existent element should resolve to the empty-string fallback"
  }
}
