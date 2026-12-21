variable "region" {
  description = "Tencent Cloud region used to query the TI-ONE training task list, e.g. `ap-guangzhou`."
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

variable "task_status_filter" {
  description = "Value of the `Status` filter of DescribeTrainingTasks used by the filtered query run; must be one of the documented training task statuses: `SUBMITTING`, `PENDING`, `STARTING`, `RUNNING`, `STOPPING`, `STOPPED`, `FAILED`, `SUCCEED`, `SUBMIT_FAILED` (e.g. `SUCCEED`)."
  type        = string
}
