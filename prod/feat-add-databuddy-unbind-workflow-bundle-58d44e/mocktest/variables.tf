variable "region" {
  description = "Tencent Cloud region (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
}

variable "secret_key" {
  description = "Tencent Cloud secret key (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
  sensitive   = true
}

variable "workspace_id" {
  description = "Workspace ID used by the unbind workflow bundle action."
  type        = string
  default     = "wsp-mock-0001"
}

variable "workflow_id" {
  description = "Workflow ID used by the unbind workflow bundle action."
  type        = string
  default     = "wf-mock-0001"
}
