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

# Business parameters of CreateScanTask (CSIP v20221121). Defaults are the
# official API documentation example values (task_mode=3, rule_ids=["tc_003"],
# standard_ids=[3,5]) so the full-config case runs without any user input; the
# minimal-config test file overrides them to null to exercise the documented
# minimal request form.

variable "task_mode" {
  description = "Detection mode of the immediate scan task. Official doc example value: 3. Set to null to omit it (default detection content)."
  type        = number
  default     = 3
}

variable "rule_ids" {
  description = "Rule collection of the immediate scan task. Official doc example value: [\"tc_003\"]. Set to null to omit it (default detection content)."
  type        = list(string)
  default     = ["tc_003"]
}

variable "standard_ids" {
  description = "Specification IDs of the immediate scan task. Official doc example value: [3,5]. Set to null to omit it (default detection content)."
  type        = list(number)
  default     = [3, 5]
}

# member_id (group account member ids) only applies to organization (group)
# master accounts; there is no auto-generatable valid value for a standalone
# account, so it is intentionally NOT covered by the online cases.
