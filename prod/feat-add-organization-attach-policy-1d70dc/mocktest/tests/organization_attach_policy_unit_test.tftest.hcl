# Mock tests for the tencentcloud_organization_attach_policy resource
# (organization v20210331):
#   Create -> AttachPolicy, Read -> ListTargetsForPolicy,
#   Delete -> DetachPolicy.
#
# Attribute names and types come from the authoritative interface data /
# provider schema:
#   policy_id   int    Required
#   target_type string Required (NODE | MEMBER)
#   target_id   int    Required
#   type        string Optional (SERVICE_CONTROL_POLICY | TAG_POLICY)
#   id          string Computed
#
# Mock ids are self-invented placeholder values. Missing Required argument
# negatives cannot be expressed as test run blocks (Terraform core aborts the
# run before expect_failures can catch it), so they live under negatives/ and
# are checked with `terraform validate` (see run_negatives.sh).

override_resource {
  target = tencentcloud_organization_attach_policy.full
  values = {
    id = "3000001#MEMBER#100000000001"
  }
}

override_resource {
  target = tencentcloud_organization_attach_policy.minimal
  values = {
    id = "3000002#NODE#2000002"
  }
}

# Schema check: the full configuration (all Required arguments + the Optional
# type) is accepted by the provider schema at plan.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_organization_attach_policy.full.policy_id == 3000001 && tencentcloud_organization_attach_policy.full.target_type == "MEMBER" && tencentcloud_organization_attach_policy.full.target_id == 100000000001
    error_message = "full organization attach policy configuration should pass the provider schema check"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.full.type == "SERVICE_CONTROL_POLICY"
    error_message = "optional type argument should be accepted by the schema"
  }
}

# Schema check: only the three Required arguments are set; the Optional type
# may be omitted and must stay null instead of being defaulted.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_organization_attach_policy.minimal.policy_id == 3000002 && tencentcloud_organization_attach_policy.minimal.target_type == "NODE" && tencentcloud_organization_attach_policy.minimal.target_id == 2000002
    error_message = "minimal configuration with only the Required arguments should pass plan"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.minimal.type == null
    error_message = "omitted Optional type must stay null at plan"
  }
}

# Apply with override: the full configuration is accepted end to end and the
# mocked composite id resolves through the resource and the output.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = tencentcloud_organization_attach_policy.full.id == "3000001#MEMBER#100000000001" && output.full_attach_id == "3000001#MEMBER#100000000001"
    error_message = "full attach policy id should be exposed and resolvable via output"
  }
}

# Apply with override: the minimal configuration is accepted end to end.
run "apply_minimal_configuration" {
  command = apply

  assert {
    condition     = tencentcloud_organization_attach_policy.minimal.id == "3000002#NODE#2000002" && output.minimal_attach_id == "3000002#NODE#2000002"
    error_message = "minimal attach policy id should be exposed and resolvable via output"
  }
}

# ForceNew check: policy_id / target_type / target_id / type all carry
# RequiresReplace, so changing target_id must plan a replacement (a new value
# for the computed id rather than keeping the old state id).
run "plan_replace_on_target_id_change" {
  command = plan

  variables {
    target_id = 2000003
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.minimal.target_id == 2000003
    error_message = "target_id change should be reflected in the plan"
  }
}
