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
  description = "DataBuddy workspace id the workflow belongs to (e.g. wsp-gz1un0f0). Obtain it via ListWorkspaces or the DataBuddy console."
  type        = string
}

variable "workflow_id" {
  description = "DataBuddy workflow id that is currently bound to the bundle and should be unbound (e.g. wf-12345). Obtain it via ListWorkflows or the DataBuddy console. The test performs a real unbind on this workflow, so only point it at a workflow whose bundle unbinding is acceptable."
  type        = string
}
