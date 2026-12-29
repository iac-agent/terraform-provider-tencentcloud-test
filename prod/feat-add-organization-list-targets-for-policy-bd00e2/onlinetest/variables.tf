# Online tests of the tencentcloud_organization_list_targets_for_policy data
# source (ListTargetsForPolicy, organization v20210331).
#
# Execution-time inputs:
#   - secret_id / secret_key: injected credentials (never committed).
#   - policy_id: dependency resource id filled in the "01 执行前置" step
#     (injected as TF_VAR_policy_id). When empty the test self-creates a
#     dedicated service control policy and destroys it at the end of the run.
# Every other variable carries a usable default so the module plans with no
# manual input.

variable "region" {
  description = "Tencent Cloud region used to issue the organization query, e.g. ap-guangzhou."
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
# Dependency resource id (page 「01 执行前置」, injected as __dep__<key>).
# Empty => the test self-creates a dedicated service control policy.
# Filled => the existing policy id is used and no policy is created.
# ---------------------------------------------------------------------------

variable "policy_id" {
  description = "ID of an existing organization service control policy (numeric id, e.g. 1234567890) whose associated targets are queried. Leave empty to let the test create and destroy its own policy."
  type        = string
  default     = ""

  validation {
    condition     = trimspace(var.policy_id) == "" || can(tonumber(var.policy_id))
    error_message = "policy_id must be a numeric policy id when provided, or be left empty."
  }
}

# ---------------------------------------------------------------------------
# Business parameters (usable defaults, no manual input needed).
# ---------------------------------------------------------------------------

variable "policy_name_prefix" {
  description = "Name prefix of the self-created service control policy; a fixed -tfagentflow suffix is appended so nothing collides with existing cloud resources."
  type        = string
  default     = "ai-online-bd00e2"

  validation {
    condition     = length(trimspace(var.policy_name_prefix)) > 0 && length("${var.policy_name_prefix}-tfagentflow") <= 128
    error_message = "policy_name_prefix must not be empty and the resulting name must be at most 128 characters."
  }
}

variable "policy_content" {
  description = "Minimal valid CAM policy document used for the self-created service control policy under test."
  type        = string
  default     = "{\"version\":\"2.0\",\"statement\":[{\"effect\":\"allow\",\"action\":\"*\",\"resource\":\"*\"}]}"
}

variable "policy_description" {
  description = "Description of the self-created service control policy."
  type        = string
  default     = "online test policy for list_targets_for_policy data source"
}

variable "policy_type" {
  description = "PolicyType filter value: SERVICE_CONTROL_POLICY (cloud default) or TAG_POLICY."
  type        = string
  default     = "SERVICE_CONTROL_POLICY"
}

variable "keyword_no_match" {
  description = "Keyword value that matches no policy target (isolated per task)."
  type        = string
  default     = "ai-online-bd00e2-nomatch"
}
