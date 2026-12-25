variable "region" {
  description = "Tencent Cloud region of the dependency TI-ONE billing resource group (e.g. ap-guangzhou). Change it only together with the dependency id."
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

# --- dependency id (filled in the "01 执行前置" form, injected as TF_VAR_*) ---

variable "resource_group_id" {
  description = "ID of an existing TI-ONE billing resource group (format ersg-xxxxxxxx) owned by the execution credentials. DescribeBillingResourceGroupAttachedWorkspaces requires it to locate the group whose attached workspaces are queried; this provider build exposes no billing-resource-group resource, so the test cannot self-create it."
  type        = string
  default     = ""
}

# --- business query input (auto-generated test value; no user input) ---

variable "ti_project_id" {
  description = "TI workspace ID used to narrow the query. Default is 0, the default workspace id used by the provider doc example."
  type        = string
  default     = "0"
}
