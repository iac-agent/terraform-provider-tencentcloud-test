provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for tencentcloud_organization_enable_policy_type
# (DescribePolicyConfig read + EnablePolicyType write, organization v20210331).
#
# Resource kind: config (switch-style declaration on an organization).
# Schema:
#   organization_id  int     Required, RequiresReplace (OrganizationId)
#   policy_type      string  Required, RequiresReplace (PolicyType)
#   id               string  Computed (<organization_id>#<policy_type>)
#   status           int     Computed (DescribePolicyConfig Status: 1=enabled)
#   type             string  Computed (DescribePolicyConfig Type)
# Write path: Create/Update both call EnablePolicyType and then read back via
# DescribePolicyConfig. Read refreshes via DescribePolicyConfig and drops the
# resource from state when Status != 1. Delete is a no-op (only removes from
# state) — the cloud-side policy type enablement is intentionally left as-is,
# per the provider's documented behavior; no DisablePolicyType call is made by
# this build. No cloud object is created by this test, and `terraform test`
# removes the resource from state at the end of the run.
#
# Dependency: the organization is NOT created here — it is an existing
# organization whose id comes from var.organization_id (dependency panel).
# ==============================================================================

locals {
  # Dependency organization id: numeric when supplied, 0 when empty (caught
  # by the precondition below so a missing dependency fails fast at plan time).
  organization_id = trimspace(var.organization_id) == "" ? 0 : tonumber(trimspace(var.organization_id))
}

resource "tencentcloud_organization_enable_policy_type" "this" {
  organization_id = local.organization_id
  policy_type     = var.policy_type_scp

  lifecycle {
    precondition {
      condition     = local.organization_id > 0
      error_message = "organization_id must be the numeric id of an existing Tencent Cloud Organization (fill it on the dependency panel), got \"\"."
    }

    precondition {
      condition     = contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.policy_type_scp)
      error_message = "policy_type_scp must be SERVICE_CONTROL_POLICY or TAG_POLICY, got \"${var.policy_type_scp}\"."
    }
  }
}

output "resource_id" {
  description = "Composite id returned by the resource (<organization_id>#<policy_type>)."
  value       = tencentcloud_organization_enable_policy_type.this.id
}

output "organization_id" {
  description = "Configured organization_id locator."
  value       = tencentcloud_organization_enable_policy_type.this.organization_id
}

output "policy_type" {
  description = "Configured policy_type locator."
  value       = tencentcloud_organization_enable_policy_type.this.policy_type
}

output "status" {
  description = "Cloud-reported DescribePolicyConfig Status (1 = enabled)."
  value       = tencentcloud_organization_enable_policy_type.this.status
}

output "type" {
  description = "Cloud-reported DescribePolicyConfig policy Type name."
  value       = tencentcloud_organization_enable_policy_type.this.type
}
