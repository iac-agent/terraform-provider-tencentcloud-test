# Online tests for tencentcloud_organization_policy
# (CreatePolicy / DescribePolicy / UpdatePolicy / DeletePolicy,
# organization v20210331).
#
# No override_resource / mock values are used: every run block applies against
# the real cloud API and asserts the values read back through DescribePolicy
# (`terraform test` destroys the created policy automatically at the end of the
# run, so nothing is left behind and no existing resource is referenced).
#
# Coverage:
#  1. apply_create_policy: Create + Read — id non-empty numeric (PolicyId),
#     name / content / type / description read back equal to the configuration,
#     outputs reflect the state.
#  2. update_policy_in_place: Update (UpdatePolicy) — name and description are
#     not ForceNew, overriding them must update the policy in place (same id)
#     and the new values must be read back; content / type stay unchanged.
#  3. plan_no_drift: idempotency — re-planning the final configuration
#     refreshes the state from DescribePolicy and must keep the same id and
#     values (no permanent/fake drift on the Optional+Computed description).

run "apply_create_policy" {
  command = apply

  # --- identity returned by CreatePolicy ---
  assert {
    condition     = tencentcloud_organization_policy.example.id != null && tencentcloud_organization_policy.example.id != ""
    error_message = "id should be the non-empty numeric PolicyId returned by CreatePolicy, got: ${tencentcloud_organization_policy.example.id}"
  }

  assert {
    condition     = can(regex("^[0-9]+$", tencentcloud_organization_policy.example.id))
    error_message = "the organization policy id must be the numeric PolicyId as a string, got: ${tencentcloud_organization_policy.example.id}"
  }

  # --- create arguments read back from DescribePolicy ---
  assert {
    condition     = tencentcloud_organization_policy.example.name == var.policy_name
    error_message = "name should be read back as ${var.policy_name}, got: ${tencentcloud_organization_policy.example.name}"
  }

  assert {
    condition     = can(jsondecode(tencentcloud_organization_policy.example.content)) && jsondecode(tencentcloud_organization_policy.example.content) == jsondecode(var.policy_content)
    error_message = "content should be read back as the configured policy document, got: ${tencentcloud_organization_policy.example.content}"
  }

  assert {
    condition     = tencentcloud_organization_policy.example.type == var.policy_type
    error_message = "type should be read back as ${var.policy_type}, got: ${tencentcloud_organization_policy.example.type}"
  }

  assert {
    condition     = tencentcloud_organization_policy.example.description == var.policy_description
    error_message = "description should be read back as ${var.policy_description}, got: ${tencentcloud_organization_policy.example.description}"
  }

  # --- outputs reflect the read-back state ---
  assert {
    condition     = output.policy_id == tencentcloud_organization_policy.example.id && output.policy_attributes.name == var.policy_name && output.policy_attributes.type == var.policy_type
    error_message = "outputs should match the resource read-back state, got id=${output.policy_id} attrs=${jsonencode(output.policy_attributes)}"
  }
}

# Update path: name and description are updatable in place through UpdatePolicy
# (no ForceNew modifier in the schema), so overriding them must keep the same
# policy id and expose the new values on read-back.
run "update_policy_in_place" {
  command = apply

  variables {
    policy_name        = var.policy_name_updated
    policy_description = var.policy_description_updated
  }

  # --- identity is unchanged: in-place update, not recreate ---
  assert {
    condition     = tencentcloud_organization_policy.example.id == run.apply_create_policy.policy_id
    error_message = "UpdatePolicy must update in place and keep the same policy id, old=${run.apply_create_policy.policy_id} new=${tencentcloud_organization_policy.example.id}"
  }

  assert {
    condition     = can(regex("^[0-9]+$", tencentcloud_organization_policy.example.id))
    error_message = "the organization policy id must stay the numeric PolicyId after the update, got: ${tencentcloud_organization_policy.example.id}"
  }

  # --- the modified fields reflect the new values ---
  assert {
    condition     = tencentcloud_organization_policy.example.name == var.policy_name_updated
    error_message = "name should be updated through UpdatePolicy and read back as ${var.policy_name_updated}, got: ${tencentcloud_organization_policy.example.name}"
  }

  assert {
    condition     = tencentcloud_organization_policy.example.description == var.policy_description_updated
    error_message = "description should be updated through UpdatePolicy and read back as ${var.policy_description_updated}, got: ${tencentcloud_organization_policy.example.description}"
  }

  # --- fields not changed by this run stay as configured ---
  assert {
    condition     = can(jsondecode(tencentcloud_organization_policy.example.content)) && jsondecode(tencentcloud_organization_policy.example.content) == jsondecode(var.policy_content) && tencentcloud_organization_policy.example.type == var.policy_type
    error_message = "content / type must stay unchanged by the update, got content=${tencentcloud_organization_policy.example.content} type=${tencentcloud_organization_policy.example.type}"
  }

  assert {
    condition     = output.policy_attributes.name == var.policy_name_updated && output.policy_attributes.description == var.policy_description_updated
    error_message = "output policy_attributes should reflect the updated values, got: ${jsonencode(output.policy_attributes)}"
  }
}

# Idempotency: re-planning the final configuration refreshes the state from
# DescribePolicy; the Optional+Computed description and the Required fields
# must stay equal to the configuration (no fake drift on future applies).
run "plan_no_drift" {
  command = plan

  variables {
    policy_name        = var.policy_name_updated
    policy_description = var.policy_description_updated
  }

  assert {
    condition     = tencentcloud_organization_policy.example.id == run.apply_create_policy.policy_id && can(regex("^[0-9]+$", tencentcloud_organization_policy.example.id))
    error_message = "re-plan must keep the existing numeric policy id (no replacement), got: ${tencentcloud_organization_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_organization_policy.example.name == var.policy_name_updated && can(jsondecode(tencentcloud_organization_policy.example.content)) && jsondecode(tencentcloud_organization_policy.example.content) == jsondecode(var.policy_content)
    error_message = "after refresh name / content should still equal the configuration, got name=${tencentcloud_organization_policy.example.name} content=${tencentcloud_organization_policy.example.content}"
  }

  assert {
    condition     = tencentcloud_organization_policy.example.type == var.policy_type && tencentcloud_organization_policy.example.description == var.policy_description_updated
    error_message = "after refresh type / description should still equal the configuration, got type=${tencentcloud_organization_policy.example.type} description=${tencentcloud_organization_policy.example.description}"
  }
}
