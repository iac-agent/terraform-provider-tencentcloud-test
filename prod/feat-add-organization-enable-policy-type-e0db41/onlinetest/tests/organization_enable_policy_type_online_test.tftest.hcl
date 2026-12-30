# Online tests for tencentcloud_organization_enable_policy_type
# (DescribePolicyConfig / EnablePolicyType, organization v20210331).
#
# No override_resource / mock values: every run block runs against the REAL
# cloud API and asserts the state produced by the real DescribePolicyConfig /
# EnablePolicyType calls.
#
# The organization is an existing dependency (var.organization_id, injected
# from the "01 执行前置" dependency panel); this test never creates or deletes
# an organization.
#
# Run blocks share state:
#   run 1 create_scp_policy_type (apply): Create path — DescribePolicyConfig
#        pre-check, EnablePolicyType, DescribePolicyConfig read-back; asserts
#        the composite id, configured locators and the cloud-reported computed
#        status / type fields.
#   run 2 refresh_plan_idempotent (plan): Read/refresh via
#        DescribePolicyConfig — both locators are RequiresReplace and
#        unchanged, so the plan must keep the same resource id.
#   run 3 replace_with_tag_policy (apply): both configurable attributes are
#        RequiresReplace, so changing policy_type replaces the resource
#        (Delete is a no-op, then Create calls DescribePolicyConfig +
#        EnablePolicyType + DescribePolicyConfig); asserts the new composite
#        id and TAG_POLICY locator.

run "create_scp_policy_type" {
  command = apply

  # --- identity: composite id organization_id#policy_type, non-empty ---
  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.id != null && tencentcloud_organization_enable_policy_type.this.id != ""
    error_message = "the resource id should be a non-empty composite id, got: ${tencentcloud_organization_enable_policy_type.this.id}"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.id == "${local.organization_id}#${var.policy_type_scp}"
    error_message = "the resource id should be organization_id#policy_type = ${local.organization_id}#${var.policy_type_scp}, got: ${tencentcloud_organization_enable_policy_type.this.id}"
  }

  # --- configured locators are retained in state ---
  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.organization_id == local.organization_id
    error_message = "organization_id should keep the configured organization id ${local.organization_id}, got: ${tencentcloud_organization_enable_policy_type.this.organization_id}"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.policy_type == var.policy_type_scp
    error_message = "policy_type should keep the configured value ${var.policy_type_scp}, got: ${tencentcloud_organization_enable_policy_type.this.policy_type}"
  }

  # --- cloud-reported computed fields are refreshed from DescribePolicyConfig ---
  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.status == 1
    error_message = "after EnablePolicyType the cloud-reported status should be 1 (enabled), got: ${tencentcloud_organization_enable_policy_type.this.status}"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.type == var.policy_type_scp
    error_message = "the cloud-reported type should be ${var.policy_type_scp}, got: ${tencentcloud_organization_enable_policy_type.this.type}"
  }

  # --- outputs resolve to the applied state ---
  assert {
    condition     = output.resource_id == tencentcloud_organization_enable_policy_type.this.id && output.organization_id == local.organization_id && output.policy_type == var.policy_type_scp && output.status == 1 && output.type == var.policy_type_scp
    error_message = "outputs should resolve to the applied state ${local.organization_id}#${var.policy_type_scp} / status=1 / type=${var.policy_type_scp}, got: ${output.resource_id} / ${output.organization_id} / ${output.policy_type} / ${output.status} / ${output.type}"
  }
}

# Idempotency: refreshing via DescribePolicyConfig with the same RequiresReplace
# locators must keep the existing resource (no replacement, no diff).
run "refresh_plan_idempotent" {
  command = plan

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.id == "${local.organization_id}#${var.policy_type_scp}"
    error_message = "re-plan must keep the existing composite id ${local.organization_id}#${var.policy_type_scp}, got: ${tencentcloud_organization_enable_policy_type.this.id}"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.organization_id == local.organization_id && tencentcloud_organization_enable_policy_type.this.policy_type == var.policy_type_scp
    error_message = "re-plan must keep the configured locators ${local.organization_id} / ${var.policy_type_scp}, got: ${tencentcloud_organization_enable_policy_type.this.organization_id} / ${tencentcloud_organization_enable_policy_type.this.policy_type}"
  }

  # --- refresh re-reads the truthful cloud values through DescribePolicyConfig ---
  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.status == 1 && tencentcloud_organization_enable_policy_type.this.type == var.policy_type_scp
    error_message = "refresh should keep cloud-reported status=1 and type=${var.policy_type_scp}, got: ${tencentcloud_organization_enable_policy_type.this.status} / ${tencentcloud_organization_enable_policy_type.this.type}"
  }
}

# Replacement path: policy_type is a RequiresReplace locator, so switching to
# TAG_POLICY must replace the resource (Delete is a no-op, then EnablePolicyType
# for TAG_POLICY + DescribePolicyConfig read-back).
run "replace_with_tag_policy" {
  command = apply

  variables {
    policy_type_scp = var.policy_type_tag
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.id == "${local.organization_id}#${var.policy_type_tag}"
    error_message = "replacing with TAG_POLICY should yield the composite id ${local.organization_id}#${var.policy_type_tag}, got: ${tencentcloud_organization_enable_policy_type.this.id}"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.organization_id == local.organization_id && tencentcloud_organization_enable_policy_type.this.policy_type == var.policy_type_tag
    error_message = "the replaced resource should retain organization_id ${local.organization_id} and policy_type ${var.policy_type_tag}, got: ${tencentcloud_organization_enable_policy_type.this.organization_id} / ${tencentcloud_organization_enable_policy_type.this.policy_type}"
  }

  assert {
    condition     = tencentcloud_organization_enable_policy_type.this.status == 1 && tencentcloud_organization_enable_policy_type.this.type == var.policy_type_tag
    error_message = "the replaced resource should report cloud status=1 and type=${var.policy_type_tag}, got: ${tencentcloud_organization_enable_policy_type.this.status} / ${tencentcloud_organization_enable_policy_type.this.type}"
  }

  assert {
    condition     = output.resource_id == tencentcloud_organization_enable_policy_type.this.id && output.policy_type == var.policy_type_tag && output.status == 1 && output.type == var.policy_type_tag
    error_message = "outputs should reflect the replaced TAG_POLICY resource, got: ${output.resource_id} / ${output.policy_type} / ${output.status} / ${output.type}"
  }
}
