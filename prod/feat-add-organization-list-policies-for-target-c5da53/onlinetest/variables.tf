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

# --- dependency id (filled in the "01 执行前置" form, injected as TF_VAR_target_id) ---

variable "target_id" {
  description = "Organization target to query: a department node ID (e.g. 2003721) or a member account UIN (12 digits) owned by the execution credentials' organization. It is the Required target_id argument of the tencentcloud_organization_list_policies_for_target data source and is only queried, never modified. Leave empty to fall back to the OwnerUIN of the execution credentials (data.tencentcloud_user_info)."
  type        = string
  default     = ""

  validation {
    condition     = var.target_id == "" || can(regex("^[0-9]+$", trimspace(var.target_id)))
    error_message = "target_id must be a non-empty numeric node ID or account UIN when provided."
  }
}

# --- auto-generated test values (no manual input channel; defaults must be usable) ---

variable "policy_type_scp" {
  description = "Policy type value used by the service-control-policy query (the API default)."
  type        = string
  default     = "SERVICE_CONTROL_POLICY"

  validation {
    condition     = contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.policy_type_scp)
    error_message = "policy_type_scp must be SERVICE_CONTROL_POLICY or TAG_POLICY."
  }
}

variable "policy_type_tag" {
  description = "Policy type value used by the tag-policy query."
  type        = string
  default     = "TAG_POLICY"

  validation {
    condition     = contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.policy_type_tag)
    error_message = "policy_type_tag must be SERVICE_CONTROL_POLICY or TAG_POLICY."
  }
}

variable "fallback_keyword" {
  description = "Keyword used by the keyword-filtered query when the target has no policy to sample a real policy name from (a syntactically valid keyword whose result may legitimately be empty)."
  type        = string
  default     = "ai-online-c5da53"
}
