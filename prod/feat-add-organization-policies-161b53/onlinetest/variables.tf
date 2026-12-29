variable "region" {
  description = "Tencent Cloud region for the online tests (e.g. ap-guangzhou)."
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

variable "scope_all" {
  description = "Scope value returning all policies: All."
  type        = string
  default     = "All"
}

variable "scope_preset" {
  description = "Scope value returning only preset policies: QCS."
  type        = string
  default     = "QCS"
}

variable "scope_custom" {
  description = "Scope value returning only custom policies: Local."
  type        = string
  default     = "Local"
}

variable "policy_type_tag" {
  description = "Policy type value selecting tag policies: TAG_POLICY."
  type        = string
  default     = "TAG_POLICY"
}

variable "keyword_no_match" {
  description = "Keyword value that matches no policy name (isolated per task)."
  type        = string
  default     = "ai-online-161b53-nomatch"
}
