# Mock tests for tencentcloud_organization_enable_policy_type
# (DescribePolicyConfig / EnablePolicyType / DisablePolicyType, organization
#  v20210331).
#
# Schema authority: the config-kind resource exposes two Required locator
# arguments (organization_id integer, policy_type string) with RequiresReplace,
# the Computed string identity attribute id formatted as
# <organization_id>#<policy_type>, and the two Computed-only cloud-reported
# attributes status (integer) and type (string) returned by
# DescribePolicyConfig. There are no Optional attributes and no nested blocks.
#
# Coverage:
#  1. plan with the SERVICE_CONTROL_POLICY configuration -> schema accepts the
#     Required integer/string locators and keeps configured values;
#  2. plan with the TAG_POLICY configuration -> schema accepts the alternative
#     policy_type value;
#  3. apply with override_resource -> configuration accepted, computed id
#     resolves through outputs/references;
#  4. Required-argument negatives (neg_missing_required_organization_id /
#     neg_missing_required_policy_type) are verified from the command line
#     (negatives/ + run_negatives.sh) because "Missing required argument" is a
#     Terraform core config error that expect_failures cannot capture.

override_resource {
  target = tencentcloud_organization_enable_policy_type.scp
  values = {
    id     = "12345#SERVICE_CONTROL_POLICY"
    status = 1
    type   = "SERVICE_CONTROL_POLICY"
  }
}

override_resource {
  target = tencentcloud_organization_enable_policy_type.tag
  values = {
    id     = "12345#TAG_POLICY"
    status = 1
    type   = "TAG_POLICY"
  }
}

# Plan-phase schema check: Required organization_id (int) + policy_type
# (SERVICE_CONTROL_POLICY) are accepted by the provider schema.
run "scp_plan" {
  command = plan

  assert {
    condition     = tencentcloud_organization_enable_policy_type.scp.organization_id == 12345 && tencentcloud_organization_enable_policy_type.scp.policy_type == "SERVICE_CONTROL_POLICY"
    error_message = "Required organization_id / policy_type should keep configured values during plan"
  }
}

# Plan-phase schema check: alternative policy_type TAG_POLICY is accepted.
run "tag_plan" {
  command = plan

  assert {
    condition     = tencentcloud_organization_enable_policy_type.tag.organization_id == 12345 && tencentcloud_organization_enable_policy_type.tag.policy_type == "TAG_POLICY"
    error_message = "policy_type TAG_POLICY should be accepted by the schema and planned"
  }
}

# Apply with override_resource: configuration accepted by the provider, mocked
# computed id resolves through state and outputs.
run "scp_apply" {
  command = apply

  assert {
    condition     = tencentcloud_organization_enable_policy_type.scp.id == "12345#SERVICE_CONTROL_POLICY" && output.scp_id == "12345#SERVICE_CONTROL_POLICY"
    error_message = "computed composite id should resolve through state and output"
  }

  assert {
    condition     = output.scp_organization_id == 12345 && output.scp_policy_type == "SERVICE_CONTROL_POLICY"
    error_message = "configured locator arguments should resolve through outputs"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.scp.status == 1 && tencentcloud_organization_enable_policy_type.scp.type == "SERVICE_CONTROL_POLICY" && output.scp_status == 1 && output.scp_type == "SERVICE_CONTROL_POLICY"
    error_message = "Computed-only status/type attributes should be accepted by the schema and resolve through outputs"
  }
}

run "tag_apply" {
  command = apply

  assert {
    condition     = tencentcloud_organization_enable_policy_type.tag.id == "12345#TAG_POLICY" && output.tag_id == "12345#TAG_POLICY"
    error_message = "tag policy composite id should resolve through state and output"
  }

  assert {
    condition     = output.tag_organization_id == 12345 && output.tag_policy_type == "TAG_POLICY"
    error_message = "tag policy locator arguments should resolve through outputs"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.tag.status == 1 && tencentcloud_organization_enable_policy_type.tag.type == "TAG_POLICY" && output.tag_status == 1 && output.tag_type == "TAG_POLICY"
    error_message = "Computed-only status/type attributes should be accepted by the schema and resolve through outputs for TAG_POLICY"
  }
}
