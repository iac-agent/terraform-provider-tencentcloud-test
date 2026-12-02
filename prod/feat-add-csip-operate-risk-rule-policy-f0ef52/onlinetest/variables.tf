variable "region" {
  description = "Tencent Cloud region (CSIP is a global security product; the region only selects the access endpoint)."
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

variable "rule_ids" {
  description = "Comma-separated custom risk rule IDs to operate on, e.g. \"csip-rule-001,csip-rule-002\" (console 安全运营中心-自定义风险规则, or the rule IDs returned by DescribeCustomRiskRules). The online test first ENABLES then DISABLES exactly these rules: after the test they are left in the DISABLED state. Only target rules whose enable/disable state change is acceptable."
  type        = string
}

variable "user_app_id" {
  description = "User AppID. Optional: leave empty to use the AppID of the account the executing credentials belong to."
  type        = number
  default     = null
}
