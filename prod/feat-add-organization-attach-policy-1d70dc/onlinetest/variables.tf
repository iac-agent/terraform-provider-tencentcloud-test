# Online tests of tencentcloud_organization_attach_policy
# (AttachPolicy / ListTargetsForPolicy / DetachPolicy, organization v20210331).
#
# Execution-time inputs:
#   - secret_id / secret_key: injected credentials (never committed).
#   - target_id: dependency resource id filled in the "01 执行前置" step
#     (injected as __dep__target_id -> TF_VAR_target_id). The attachment binds
#     an existing organization target (department node ID, or member UIN when
#     target_type = MEMBER); this test never creates or deletes an
#     organization node/member, so the target id must be supplied.
#   - policy_id: optional dependency id (__dep__policy_id -> TF_VAR_policy_id).
#     When empty the test self-creates a dedicated service control policy
#     (tencentcloud_organization_org_manage_policy) and destroys it at the end
#     of the run.
# Every other variable carries a usable default so the module plans without
# any manual business-parameter input.

variable "region" {
  description = "Tencent Cloud region for the online tests (e.g. ap-guangzhou). Organization is a global product; ap-guangzhou is a safe default."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

# ---------------------------------------------------------------------------
# Dependency resource ids (page 「01 执行前置」, injected as __dep__<key>).
# ---------------------------------------------------------------------------

variable "target_id" {
  description = "ID of an existing Tencent Cloud Organization target the policy is attached to: a department node ID (default target_type = NODE) or a member account UIN (target_type = MEMBER). The target is only bound/unbound, never created or modified. Must be filled in the dependency panel."
  type        = string
  default     = ""

  validation {
    condition     = trimspace(var.target_id) == "" || can(regex("^[0-9]+$", trimspace(var.target_id)))
    error_message = "target_id must be a numeric department node ID or member account UIN when provided."
  }
}

variable "policy_id" {
  description = "ID of an existing organization service control policy (numeric id, e.g. 1234567890) to attach. Leave empty to let the test create and destroy its own policy."
  type        = string
  default     = ""

  validation {
    condition     = trimspace(var.policy_id) == "" || can(regex("^[0-9]+$", trimspace(var.policy_id)))
    error_message = "policy_id must be a numeric policy id when provided, or be left empty to let the test create its own policy."
  }
}

# ---------------------------------------------------------------------------
# Business parameters (usable defaults, no manual input needed).
# ---------------------------------------------------------------------------

variable "target_type" {
  description = "TargetType argument of AttachPolicy: NODE (department, default) or MEMBER (member account). Must match the kind of id supplied in target_id."
  type        = string
  default     = "NODE"

  validation {
    condition     = contains(["NODE", "MEMBER"], var.target_type)
    error_message = "target_type must be NODE or MEMBER."
  }
}

variable "attach_policy_type" {
  description = "Optional `type` argument of the attachment: SERVICE_CONTROL_POLICY (default) or TAG_POLICY. The replace run block overrides it to null to exercise the omitted-Optional path (cloud defaults to SERVICE_CONTROL_POLICY)."
  type        = string
  default     = "SERVICE_CONTROL_POLICY"
  nullable    = true

  validation {
    condition     = var.attach_policy_type == null || contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.attach_policy_type)
    error_message = "attach_policy_type must be SERVICE_CONTROL_POLICY, TAG_POLICY or null."
  }
}

variable "policy_name" {
  description = "Name of the self-created organization service control policy (used only when policy_id is left empty). Unique per task."
  type        = string
  default     = "ai-online-1d70dc"

  validation {
    condition     = length(trimspace(var.policy_name)) > 0 && length(var.policy_name) <= 128
    error_message = "policy_name must be 1~128 characters long."
  }
}

variable "policy_content" {
  description = "Minimal valid CAM policy document used for the self-created organization service control policy."
  type        = string
  default     = "{\"version\":\"2.0\",\"statement\":[{\"effect\":\"allow\",\"action\":\"*\",\"resource\":\"*\"}]}"
}

variable "policy_description" {
  description = "Description of the self-created organization service control policy."
  type        = string
  default     = "online test policy for attach_policy ai-online-1d70dc"
}
