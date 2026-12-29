# Mock tests for the tencentcloud_organization_policies data source
# (ListPolicies, organization v20210331).
#
# Authoritative shape (IACP interface tree + provider schema):
#   Optional inputs : keyword (string), policy_type (string), scope (string)
#   Computed outputs: id (string, random token fwHelper.BuildToken())
#                     list (list of object: add_time, attached_times,
#                           description, policy_name, policy_id, update_time, type)
# No argument is Required, so there is no Missing required argument negative case.
#
# Mock mode never executes the provider Read; the value of these runs is the
# schema validation Terraform performs on plan, plus output/reference
# resolution on apply.

override_data {
  target = data.tencentcloud_organization_policies.minimal
  values = {
    id = "mock-organization-policies-token-minimal-161b53"
  }
}

override_data {
  target = data.tencentcloud_organization_policies.full
  values = {
    id = "mock-organization-policies-token-full-161b53"
  }
}

# Schema check: all arguments are Optional, so an empty block must pass plan.
run "plan_minimal" {
  command = plan

  assert {
    condition     = data.tencentcloud_organization_policies.minimal.keyword == null
    error_message = "omitted Optional keyword should stay null"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.minimal.policy_type == null && data.tencentcloud_organization_policies.minimal.scope == null
    error_message = "omitted Optional policy_type / scope should stay null"
  }
}

# Schema check: the full filter configuration must be accepted at plan.
run "plan_full_configuration" {
  command = plan

  assert {
    condition = (
      data.tencentcloud_organization_policies.full.keyword == "tf-example-policy" &&
      data.tencentcloud_organization_policies.full.policy_type == "SERVICE_CONTROL_POLICY" &&
      data.tencentcloud_organization_policies.full.scope == "All"
    )
    error_message = "keyword / policy_type / scope should be accepted by the schema and preserved in the plan"
  }
}

# Apply + override: minimal configuration resolves and its token id is exposed.
run "apply_minimal" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_policies.minimal.id == "mock-organization-policies-token-minimal-161b53"
    error_message = "minimal data source id should resolve to the mocked override value"
  }

  assert {
    condition     = output.minimal_policies_id == "mock-organization-policies-token-minimal-161b53"
    error_message = "output minimal_policies_id should reference the data source id"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.minimal.keyword == null
    error_message = "minimal data source should keep omitted keyword as null in state"
  }
}

# Apply + override: full configuration resolves, inputs retained, list output readable.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_policies.full.id == "mock-organization-policies-token-full-161b53" && output.full_policies_id == "mock-organization-policies-token-full-161b53"
    error_message = "full data source id should resolve and be exposed through output"
  }

  assert {
    condition = (
      data.tencentcloud_organization_policies.full.keyword == "tf-example-policy" &&
      data.tencentcloud_organization_policies.full.policy_type == "SERVICE_CONTROL_POLICY" &&
      data.tencentcloud_organization_policies.full.scope == "All"
    )
    error_message = "full data source should retain keyword / policy_type / scope in state"
  }

  assert {
    condition     = output.full_policies_list == null || length(output.full_policies_list) == 0
    error_message = "unmocked computed list attribute should resolve to an empty/null list without error"
  }
}
