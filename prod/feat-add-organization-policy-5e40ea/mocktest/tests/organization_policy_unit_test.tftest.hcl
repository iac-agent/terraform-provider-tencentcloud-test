# Mock tests for the tencentcloud_organization_policy resource (organization
# v20210331):
#   Create -> CreatePolicy, Read -> DescribePolicy,
#   Update -> UpdatePolicy, Delete -> DeletePolicy.
#
# Attribute names and types come from the authoritative interface data /
# provider schema:
#   name        string Required
#   content     string Required
#   type        string Required  (SERVICE_CONTROL_POLICY | TAG_POLICY)
#   description string Optional+Computed
#   id          string Computed
#
# Mock ids / descriptions are self-invented placeholder values. Missing
# Required argument negatives cannot be expressed as test run blocks (Terraform
# core aborts the run before expect_failures can catch it), so they live under
# negatives/ and are checked with `terraform validate` (see run_negatives.sh).

override_resource {
  target = tencentcloud_organization_policy.full
  values = {
    id          = "1234501"
    description = "mock description full"
  }
}

override_resource {
  target = tencentcloud_organization_policy.minimal
  values = {
    id          = "1234502"
    description = "mock description minimal"
  }
}

# Schema check: the full configuration (all Required arguments + the Optional
# description) is accepted by the provider schema and planned with the given
# variable values.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_organization_policy.full.name == "tf-mock-policy-full" && tencentcloud_organization_policy.full.type == "SERVICE_CONTROL_POLICY" && tencentcloud_organization_policy.full.description == "created by tf mock test"
    error_message = "full organization policy configuration should pass the provider schema check"
  }
}

# Schema check: only the three Required arguments (name, content, type) are
# set; the Optional+Computed description may be omitted and must still pass
# plan.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_organization_policy.minimal.name == "tf-mock-policy-minimal" && tencentcloud_organization_policy.minimal.type == "TAG_POLICY" && tencentcloud_organization_policy.minimal.content == "{\"version\":\"2.0\",\"statement\":[]}"
    error_message = "minimal configuration with only the Required arguments should pass plan"
  }
}

# Apply with override: both resources are accepted end to end, the mocked ids
# resolve through outputs and the reference map.
run "apply_create_policies" {
  command = apply

  assert {
    condition     = output.policy_ids == ["1234501", "1234502"]
    error_message = "policy_ids output should resolve both mocked ids, got: ${jsonencode(output.policy_ids)}"
  }

  assert {
    condition     = output.policy_id_by_name["tf-mock-policy-minimal"] == "1234502" && length(output.policy_id_by_name) == 2
    error_message = "policy_id_by_name output should map both mocked policies by name"
  }
}

# Update path: name / content / description are updatable in place (no
# ForceNew), so a plan with changed values must keep the existing id instead of
# planning a replacement.
run "plan_update_in_place" {
  command = plan

  variables {
    name        = "tf-mock-policy-renamed"
    content     = "{\"version\":\"2.0\",\"statement\":[{\"effect\":\"deny\"}]}"
    description = "updated description"
  }

  assert {
    condition     = tencentcloud_organization_policy.full.id == "1234501" && tencentcloud_organization_policy.full.name == "tf-mock-policy-renamed" && tencentcloud_organization_policy.full.description == "updated description"
    error_message = "changing name/content/description should be an in-place update keeping id 1234501"
  }
}

# Update apply with override: the updated configuration is accepted and the id
# stays the same.
run "apply_update_in_place" {
  command = apply

  variables {
    name        = "tf-mock-policy-renamed"
    content     = "{\"version\":\"2.0\",\"statement\":[{\"effect\":\"deny\"}]}"
    description = "updated description"
  }

  assert {
    condition     = tencentcloud_organization_policy.full.id == "1234501" && output.full_policy.name == "tf-mock-policy-renamed" && output.full_policy.description == "updated description"
    error_message = "in-place update should retain the mocked id and accept the new name/description, got: ${jsonencode(output.full_policy)}"
  }
}
