provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for tencentcloud_organization_attach_policy
# (AttachPolicy / ListTargetsForPolicy / DetachPolicy, organization v20210331,
# terraform-plugin-framework attachment resource):
#   Create -> AttachPolicy (+ ListTargetsForPolicy read-back inside Create)
#   Read   -> ListTargetsForPolicy (binding looked up by policy_id/target_type/
#             target_id; dropped from state when it is gone on the cloud)
#   Delete -> DetachPolicy (only removes the binding, policy and target stay)
#
# Schema:
#   policy_id   int    Required, RequiresReplace (AttachPolicy.PolicyId)
#   target_type string Required, RequiresReplace (NODE | MEMBER)
#   target_id   int    Required, RequiresReplace (department id or member Uin)
#   type        string Optional, RequiresReplace (SERVICE_CONTROL_POLICY |
#               TAG_POLICY, cloud default SERVICE_CONTROL_POLICY)
#   id          string Computed (<policy_id>#<target_type>#<target_id>)
#
# Every configurable attribute is RequiresReplace, so there is no in-place
# Update: changing `type` replaces the attachment (DetachPolicy then
# AttachPolicy), which the last run block exercises by omitting the Optional
# `type`.
#
# Dependencies:
#   - target_id (dependency panel): an existing department node ID (default
#     target_type = NODE) or member UIN; never created or deleted here.
#   - policy_id (dependency panel, optional): an existing service control
#     policy; when empty a dedicated policy is self-created below and
#     destroyed by `terraform test` at the end of the run. Policies and
#     attachments are free of charge.
# No existing cloud resource is modified beyond binding/unbinding the given
# target, and no parameter value / credential is committed to the repo.
# ==============================================================================

locals {
  # Dependency policy: user-supplied id wins, otherwise self-create one.
  use_self_policy = trimspace(var.policy_id) == ""
  policy_id       = local.use_self_policy ? tonumber(tencentcloud_organization_org_manage_policy.this[0].policy_id) : tonumber(trimspace(var.policy_id))

  # Dependency target: numeric id supplied from the dependency panel; 0 when
  # empty so the precondition fails with a clear message at plan time.
  target_id = trimspace(var.target_id) == "" ? 0 : tonumber(trimspace(var.target_id))
}

# Dependency: dedicated service control policy, created only when no existing
# policy_id is supplied. Free of charge; destroyed at the end of the run.
resource "tencentcloud_organization_org_manage_policy" "this" {
  count = local.use_self_policy ? 1 : 0

  name        = var.policy_name
  content     = var.policy_content
  type        = "SERVICE_CONTROL_POLICY"
  description = var.policy_description
}

# Resource under test: the policy-to-target attachment (composite id).
resource "tencentcloud_organization_attach_policy" "example" {
  policy_id   = local.policy_id
  target_type = var.target_type
  target_id   = local.target_id
  type        = var.attach_policy_type

  lifecycle {
    precondition {
      condition     = local.target_id > 0
      error_message = "target_id must be provided: an existing Tencent Cloud Organization department node ID (target_type = NODE, default) or member account UIN (target_type = MEMBER). Fill it in the dependency panel."
    }

    precondition {
      condition     = contains(["NODE", "MEMBER"], var.target_type)
      error_message = "target_type must be NODE or MEMBER, got \"${var.target_type}\"."
    }

    precondition {
      condition     = var.attach_policy_type == null || contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.attach_policy_type)
      error_message = "attach_policy_type must be SERVICE_CONTROL_POLICY, TAG_POLICY or null, got \"${jsonencode(var.attach_policy_type)}\"."
    }
  }
}

output "attachment_id" {
  description = "Composite id of the attachment: <policy_id>#<target_type>#<target_id>."
  value       = tencentcloud_organization_attach_policy.example.id
}

output "attachment_policy_id" {
  description = "Policy id bound by the attachment (self-created or supplied)."
  value       = tencentcloud_organization_attach_policy.example.policy_id
}

output "attachment_target_type" {
  description = "Target type of the attachment (NODE or MEMBER)."
  value       = tencentcloud_organization_attach_policy.example.target_type
}

output "attachment_target_id" {
  description = "Target id of the attachment."
  value       = tencentcloud_organization_attach_policy.example.target_id
}

output "attachment_type" {
  description = "Optional policy type of the attachment (null when omitted)."
  value       = tencentcloud_organization_attach_policy.example.type
}

output "policy_id" {
  description = "Policy id used by the attachment (self-created or supplied)."
  value       = local.policy_id
}

output "target_id" {
  description = "Numeric target id of the attachment (from the dependency panel)."
  value       = local.target_id
}

output "target_type" {
  description = "Target type configured on the attachment."
  value       = var.target_type
}

output "use_self_policy" {
  description = "True when the test created its own dedicated service control policy."
  value       = local.use_self_policy
}
