variable "region" {
  description = "Tencent Cloud region (Config v20220802 must be available there). Safe default: ap-guangzhou."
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

# --- business parameters (usable defaults, no manual input needed) ---

variable "name_prefix" {
  description = "Prefix of the names of the config account group and aggregate config rule created by this test; a fixed -tfagentflow suffix is appended so nothing can collide with existing cloud resources."
  type        = string
  default     = "ai-online-b311d8"

  validation {
    condition     = length(trimspace(var.name_prefix)) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "rule_identifier" {
  description = "Identifier of the system preset aggregate config rule used by this test."
  type        = string
  default     = "cam-user-group-bound"
}

variable "rule_resource_type" {
  description = "Resource type the aggregate config rule applies to (QCS style)."
  type        = string
  default     = "QCS::CAM::User"
}

variable "risk_level" {
  description = "Risk level of the aggregate config rule: 1 (high), 2 (medium), 3 (low)."
  type        = number
  default     = 3
}

variable "compliance_types" {
  description = "Valid values of the compliance_type filter: COMPLIANT / NON_COMPLIANT."
  type        = list(string)
  default     = ["COMPLIANT", "NON_COMPLIANT"]
}

variable "nonexist_resource_type" {
  description = "Syntactically valid but non-existent resource type used as the resource_type filter when the rule has no evaluation result to sample a real type from (an empty filtered result is acceptable)."
  type        = string
  default     = "QCS::Mock::NoSuchResource"
}

variable "nonexist_owner_id" {
  description = "Syntactically valid but non-existent resource owner UIN used as the resource_owner_id filter when the rule has no evaluation result to sample a real owner from (an empty filtered result is acceptable)."
  type        = number
  default     = 1
}

variable "owner_uin" {
  description = "Creator UIN of the account group (aggregator). Optional: leave empty to use the OwnerUIN of the execution credentials (data.tencentcloud_user_info)."
  type        = string
  default     = null
}
