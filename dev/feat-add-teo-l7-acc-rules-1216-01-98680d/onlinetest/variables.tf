variable "region" {
  description = "Tencent Cloud region used by the provider block, e.g. ap-guangzhou. TEO is a global service, the region only selects the API endpoint."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "zone_id" {
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_l7_acc_rules_1216_01 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "rule_id_filter" {
  description = "Value of the rule-id filter used by the filtered query (an optional filter of DescribeL7AccRules): the ID of an existing L7 acceleration rule of that site, format rule-xxxxxxxx. May match zero or one rule; the assertions only require every returned rule to carry this rule_id."
  type        = string

  validation {
    condition     = can(regex("^rule-[a-z0-9]+$", var.rule_id_filter))
    error_message = "rule_id_filter must look like rule-xxxxxxxx."
  }
}
