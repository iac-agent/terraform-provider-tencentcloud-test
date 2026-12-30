# Online tests for tencentcloud_organization_attach_policy
# (AttachPolicy / ListTargetsForPolicy / DetachPolicy, organization v20210331).
#
# No override_resource / mock values are used: every run block applies against
# the REAL cloud API and asserts what the cloud returned through
# ListTargetsForPolicy (the read-back path used by both Create and Read).
#
# Prerequisites (dependency panel, injected as TF_VAR_*):
#   - target_id: an existing department node ID (target_type = NODE, default)
#     or a member account UIN (target_type = MEMBER) of the organization.
#   - policy_id: optional existing service control policy; when empty the test
#     self-creates a dedicated policy and destroys it at the end of the run.
#
# Coverage:
#   1. apply_attach_policy: Create + Read — composite id
#      <policy_id>#<target_type>#<target_id>, AttachPolicy then
#      ListTargetsForPolicy read-back succeeds (Create errors out if the
#      binding is not readable back), configured attributes are retained.
#   2. plan_no_drift_after_apply: Read/refresh via ListTargetsForPolicy — the
#      binding must still be present on the cloud and every RequiresReplace
#      attribute must match the configuration (no diff / no replacement).
#   3. apply_replace_with_default_type: `type` omitted (null) — all attributes
#      are RequiresReplace, so omitting the Optional `type` replaces the
#      attachment (DetachPolicy then AttachPolicy + read-back); the composite
#      id stays the same and `type` reads back null in state.

run "apply_attach_policy" {
  command = apply

  # --- identity: composite id <policy_id>#<target_type>#<target_id> ---
  assert {
    condition     = tencentcloud_organization_attach_policy.example.id != null && tencentcloud_organization_attach_policy.example.id != ""
    error_message = "the attachment id should be a non-empty composite id, got: ${tencentcloud_organization_attach_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.id == format("%d#%s#%d", local.policy_id, var.target_type, local.target_id)
    error_message = "the composite id should be <policy_id>#<target_type>#<target_id> = ${local.policy_id}#${var.target_type}#${local.target_id}, got: ${tencentcloud_organization_attach_policy.example.id}"
  }

  # --- configured attributes are retained in state (Create only succeeds
  # after ListTargetsForPolicy reports the binding) ---
  assert {
    condition     = tencentcloud_organization_attach_policy.example.policy_id == local.policy_id
    error_message = "policy_id should read back as ${local.policy_id}, got: ${tencentcloud_organization_attach_policy.example.policy_id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.target_type == var.target_type
    error_message = "target_type should read back as ${var.target_type}, got: ${tencentcloud_organization_attach_policy.example.target_type}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.target_id == local.target_id
    error_message = "target_id should read back as ${local.target_id}, got: ${tencentcloud_organization_attach_policy.example.target_id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.type == var.attach_policy_type
    error_message = "type should read back as ${jsonencode(var.attach_policy_type)}, got: ${jsonencode(tencentcloud_organization_attach_policy.example.type)}"
  }

  # --- outputs resolve to the applied state ---
  assert {
    condition     = output.attachment_id == tencentcloud_organization_attach_policy.example.id && output.attachment_policy_id == local.policy_id && output.attachment_target_type == var.target_type && output.attachment_target_id == local.target_id && output.attachment_type == var.attach_policy_type
    error_message = "outputs should resolve to the applied attachment state, got id=${output.attachment_id} policy_id=${output.attachment_policy_id} target_type=${output.attachment_target_type} target_id=${output.attachment_target_id} type=${jsonencode(output.attachment_type)}"
  }
}

# Idempotency: re-planning the same configuration refreshes the state through
# Read (ListTargetsForPolicy). If the binding were missing on the cloud the
# provider would drop it from state and plan a recreation (id becomes
# unknown / changes); a refresh error would also fail the run.
run "plan_no_drift_after_apply" {
  command = plan

  assert {
    condition     = tencentcloud_organization_attach_policy.example.id == format("%d#%s#%d", local.policy_id, var.target_type, local.target_id)
    error_message = "re-plan must keep the existing attachment id ${local.policy_id}#${var.target_type}#${local.target_id} (binding still present on the cloud), got: ${tencentcloud_organization_attach_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.policy_id == local.policy_id && tencentcloud_organization_attach_policy.example.target_type == var.target_type && tencentcloud_organization_attach_policy.example.target_id == local.target_id
    error_message = "after refresh the identifiers should stay ${local.policy_id}/${var.target_type}/${local.target_id}, got: ${tencentcloud_organization_attach_policy.example.policy_id}/${tencentcloud_organization_attach_policy.example.target_type}/${tencentcloud_organization_attach_policy.example.target_id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.type == var.attach_policy_type
    error_message = "after refresh the Optional type should stay ${jsonencode(var.attach_policy_type)}, got: ${jsonencode(tencentcloud_organization_attach_policy.example.type)}"
  }
}

# Replacement path: every configurable attribute (policy_id / target_type /
# target_id / type) carries RequiresReplace, so omitting the Optional `type`
# must replace the attachment (DetachPolicy, then AttachPolicy + read-back).
# With the same policy/target/type the composite id must stay identical and
# the Optional type must be null in state.
run "apply_replace_with_default_type" {
  command = apply

  variables {
    attach_policy_type = null
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.id == format("%d#%s#%d", local.policy_id, var.target_type, local.target_id)
    error_message = "replacing without the Optional type must keep the same composite id ${local.policy_id}#${var.target_type}#${local.target_id}, got: ${tencentcloud_organization_attach_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.policy_id == local.policy_id && tencentcloud_organization_attach_policy.example.target_type == var.target_type && tencentcloud_organization_attach_policy.example.target_id == local.target_id
    error_message = "the replaced attachment should retain policy_id ${local.policy_id} / target_type ${var.target_type} / target_id ${local.target_id}, got: ${tencentcloud_organization_attach_policy.example.policy_id}/${tencentcloud_organization_attach_policy.example.target_type}/${tencentcloud_organization_attach_policy.example.target_id}"
  }

  assert {
    condition     = tencentcloud_organization_attach_policy.example.type == null
    error_message = "when the Optional type is omitted it should stay null in state (cloud default SERVICE_CONTROL_POLICY is not forced back), got: ${jsonencode(tencentcloud_organization_attach_policy.example.type)}"
  }

  assert {
    condition     = output.attachment_id == format("%d#%s#%d", local.policy_id, var.target_type, local.target_id) && output.attachment_type == null
    error_message = "outputs should reflect the replaced attachment: id=${output.attachment_id} type=${jsonencode(output.attachment_type)}"
  }
}
