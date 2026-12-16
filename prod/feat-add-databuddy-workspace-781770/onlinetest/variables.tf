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

variable "workspace_name_prefix" {
  description = "Prefix of the DataBuddy workspace name. The final name is `<prefix>-tfagentflow`; workspace names must be unique, so change the prefix when it is already taken."
  type        = string
}

variable "description" {
  description = "Description of the DataBuddy workspace. Overridden by the second run of the online test to exercise UpdateWorkspace."
  type        = string
  default     = "tf-agentflow online test workspace"
}
