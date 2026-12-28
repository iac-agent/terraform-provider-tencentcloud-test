variable "region" {
  description = "Tencent Cloud region where the online notebook is created, e.g. `ap-guangzhou`."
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

variable "notebook_name" {
  description = "Name of the notebook under test. Unique per task (suffix = last 6 chars of the task id), starts with a letter and only uses letters / digits / hyphen, so it satisfies the 60-char naming rule of CreateNotebook."
  type        = string
  default     = "ai-online-1fddb7"
}

variable "notebook_description" {
  description = "Description written to the notebook at create time (ModifyNotebook later updates it)."
  type        = string
  default     = "agentflow online test notebook, auto destroyed"
}

variable "updated_description" {
  description = "Description used by the second run block to exercise the in-place ModifyNotebook update path."
  type        = string
  default     = "agentflow online test notebook, updated in place"
}

variable "instance_type" {
  description = "Postpaid compute spec of the notebook. Fixed to the cheapest CPU spec TI.S.LARGE.POST (4C8G) to keep the cost minimal."
  type        = string
  default     = "TI.S.LARGE.POST"
}

variable "automatic_stop_time" {
  description = "Automatic stop time in hours. The smallest legal value 1 bounds the billing duration even if destroy were interrupted."
  type        = number
  default     = 1
}

variable "volume_size_in_gb" {
  description = "Cloud disk storage size in GB (CLOUD_PREMIUM). 20 GB is the smallest value accepted by the console and keeps storage cost minimal."
  type        = number
  default     = 20
}

variable "env_name" {
  description = "Name of the custom environment variable injected into the notebook."
  type        = string
  default     = "AGENTFLOW_ENV"
}

variable "env_value" {
  description = "Value of the custom environment variable injected into the notebook."
  type        = string
  default     = "online-test"
}

variable "tag_key" {
  description = "Tag key bound to the notebook through ModifyNotebookTags."
  type        = string
  default     = "createdBy"
}

variable "tag_value" {
  description = "Tag value bound to the notebook through ModifyNotebookTags."
  type        = string
  default     = "agentflow-online"
}
