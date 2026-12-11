variable "region" {
  description = "Tencent Cloud region (DataBuddy must be available in that region)."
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

variable "workspace_id" {
  description = "DataBuddy workspace id the analysis space is created in. It can be obtained from the current DataBuddy workspace context."
  type        = string
}

variable "name_prefix" {
  description = "Prefix of the analysis space name. The final name is `<prefix>-tfagentflow`; names are unique within the same enterprise and workspace, so change the prefix when it is already taken."
  type        = string
}

variable "description" {
  description = "Description of the analysis space. Overridden by the second run of the online test to exercise UpdateAnalysisSpace."
  type        = string
  default     = "tf-agentflow online test analysis space"
}

variable "example_questions" {
  description = "Example questions of the analysis space (up to 20 items, each up to 500 characters)."
  type        = list(string)
  default     = ["如何统计上个月的订单总额?", "列出销售额最高的10个商品"]
}
