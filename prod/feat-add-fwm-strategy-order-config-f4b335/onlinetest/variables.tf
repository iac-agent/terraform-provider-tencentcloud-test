variable "region" {
  description = "Tencent Cloud region where the Firewall Manager (fwm) strategy lives (e.g. ap-guangzhou). Must match the region the strategy was created in."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "strategy_id" {
  description = "ID of the existing Firewall Manager strategy whose receiver accounts and priority order the online test rewrites (e.g. fwms-xxxxxx, from the tencentcloud_fwm_strategy resource id or the FWM console). The strategy must already exist and belong to the credentials used at execution time; its receiver/priority configuration is overwritten by the test apply and must not hold values that need to be preserved."
  type        = string
}

variable "group_id" {
  description = "Rule group ID written to the strategy by the online test (e.g. fwmrg-xxxxxx). Must exist in Firewall Manager; the strategy's current group binding is replaced by the test apply."
  type        = string
}

variable "sequence" {
  description = "Priority written to the strategy by the online test (integer, e.g. 10)."
  type        = number
}

variable "receive_account" {
  description = "List of tenant UINs written as dispatch rule receive accounts by the online test (e.g. [\"100011949846\"])."
  type        = list(string)
}

variable "receive_group" {
  description = "List of account group IDs written as dispatch rule receive groups by the online test (e.g. [\"acg-xxxxxx\"])."
  type        = list(string)
}