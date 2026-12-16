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
  description = "DataBuddy workspace id the folder is created in. It can be obtained from the current DataBuddy workspace context."
  type        = string
}

variable "folder_name" {
  description = "Name of the folder. The final name is `<prefix>-tfagentflow`; folder names are unique within the same workspace, so change the prefix when it is already taken."
  type        = string
}

variable "folder_name_updated" {
  description = "New folder name used by the second run of the online test to exercise UpdateFolder (rename, OperationType=1). Must differ from var.folder_name."
  type        = string
}
