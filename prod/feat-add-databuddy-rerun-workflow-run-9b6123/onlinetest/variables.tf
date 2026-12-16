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
  description = "DataBuddy workflow id whose run should be rerun (e.g. wf-12345). Obtain it via ListWorkflows or the DataBuddy console."
  type        = string
}

variable "workflow_run_id" {
  description = "DataBuddy workflow run id to rerun (e.g. wfr-12345). Obtain it via ListWorkflowRuns or the DataBuddy console. The test performs a REAL rerun on this run, so only point it at a run that is safe to rerun."
  type        = string
}

variable "run_type" {
  description = "Run type for the rerun: 1 = normal run, 2 = advanced run."
  type        = number
}
