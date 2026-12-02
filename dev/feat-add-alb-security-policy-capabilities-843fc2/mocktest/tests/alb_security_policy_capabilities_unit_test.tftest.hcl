# Mock tests for the tencentcloud_alb_security_policy_capabilities data
# source (DescribeSecurityPolicyCapabilities, ALB v20251030).
#
# The data source takes no business input and returns a computed
# security_policy_capabilities list (framework ListNestedAttribute) plus a
# random-token id.
#
# Mocking the nested list directly is not possible on Terraform 1.11: both
# override_data values and mock_provider mock_data defaults yield a tuple
# which fails to convert to the framework "list of object" type
# ("expected object type, found tuple"), and tolist() is not supported in
# mock values either. So security_policy_capabilities is left unmocked
# (Terraform fills it with a synthesized empty value) and the assertions
# verify the id wiring and the resulting empty-list state, while the
# element-level mapping (tls_version / ciphers) is covered by the Go unit
# tests in the provider repository.

override_data {
  target = data.tencentcloud_alb_security_policy_capabilities.all
  values = {
    id = "spc-mock-843fc2"
  }
}

run "plan_without_arguments" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.all.id != null
    error_message = "the data source should be planable without any required argument"
  }

  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities) == 0
    error_message = "security_policy_capabilities should stay an empty list before apply"
  }
}

run "query_security_policy_capabilities" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.all.id == "spc-mock-843fc2"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities) == 0
    error_message = "unmocked security_policy_capabilities should be an empty list in state"
  }
}
