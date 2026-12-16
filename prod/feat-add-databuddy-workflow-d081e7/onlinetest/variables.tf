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
  description = "DataBuddy workspace id the workflow is created in (obtainable through ListWorkspaces)."
  type        = string
}

variable "name_prefix" {
  description = "Prefix of the workflow name. The final workflow_name is `<prefix>-tfagentflow`; workflow names are unique within the same workspace, so change the prefix when it is already taken."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]{0,64}$", var.name_prefix))
    error_message = "name_prefix must be 1-65 characters long and may only contain letters, digits, underscores and hyphens."
  }
}

variable "description" {
  description = "Description of the workflow. Overridden by the second run of the online test to exercise UpdateWorkflow."
  type        = string
  default     = "tf-agentflow online test workflow"
}
