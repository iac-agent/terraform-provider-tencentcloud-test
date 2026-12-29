# Online tests of tencentcloud_organization_policy (organization v20210331).
#
# Only the credentials are injected at execution time; every other variable
# carries a usable default so the module plans with no manual input. No
# parameter value or secret is committed to this repository.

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

# --- business parameters (auto-generated test values; usable defaults) ---

variable "policy_name" {
  description = "Name of the organization policy created by the create run. Unique per task (ai-online-<task id suffix>), 1~128 chars of letters, digits, underscores or hyphens."
  type        = string
  default     = "ai-online-5e40ea"

  validation {
    condition     = length(var.policy_name) >= 1 && length(var.policy_name) <= 128
    error_message = "policy_name must be 1~128 characters long."
  }
}

variable "policy_name_updated" {
  description = "New policy name applied by the in-place update run (UpdatePolicy.Name). Must differ from policy_name."
  type        = string
  default     = "ai-online-5e40ea-renamed"

  validation {
    condition     = length(var.policy_name_updated) >= 1 && length(var.policy_name_updated) <= 128 && var.policy_name_updated != var.policy_name
    error_message = "policy_name_updated must be 1~128 characters long and differ from policy_name."
  }
}

variable "policy_content" {
  description = "Policy content (CAM policy syntax) written by the create run. Minimal valid service-control-policy document."
  type        = string
  default     = "{\"version\":\"2.0\",\"statement\":[{\"effect\":\"allow\",\"action\":\"*\",\"resource\":\"*\"}]}"

  validation {
    condition     = can(jsondecode(var.policy_content))
    error_message = "policy_content must be a valid JSON policy document (CAM policy syntax)."
  }
}

variable "policy_type" {
  description = "Policy type (CreatePolicy.Type): SERVICE_CONTROL_POLICY or TAG_POLICY. Defaults to SERVICE_CONTROL_POLICY, the API default."
  type        = string
  default     = "SERVICE_CONTROL_POLICY"

  validation {
    condition     = contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.policy_type)
    error_message = "policy_type must be SERVICE_CONTROL_POLICY or TAG_POLICY."
  }
}

variable "policy_description" {
  description = "Description of the organization policy written by the create run (CreatePolicy.Description)."
  type        = string
  default     = "created by terraform online test ai-online-5e40ea"
}

variable "policy_description_updated" {
  description = "New description applied by the in-place update run (UpdatePolicy.Description). Must differ from policy_description."
  type        = string
  default     = "updated by terraform online test ai-online-5e40ea"

  validation {
    condition     = var.policy_description_updated != var.policy_description
    error_message = "policy_description_updated must differ from policy_description."
  }
}
