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
  description = "Value of the `Status` filter of DescribeTrainingTasks used by the status-filtered query; one of SUBMITTING/PENDING/STARTING/RUNNING/STOPPING/STOPPED/FAILED/SUCCEED/SUBMIT_FAILED. Defaults to `SUCCEED` (a legal enum value; an empty result is acceptable)."
  type        = string
  default     = "SUCCEED"
}

variable "filter_task_id" {
  description = "Value of the `Id` filter of DescribeTrainingTasks used by the task-id exact-match query, e.g. `train-23091792777383936`. Defaults to a syntactically valid but non-existent id so the query returns an empty list."
  type        = string
  default     = "train-23091792777383936"
}

variable "tag_key" {
  description = "Tag key used by the tag-filtered query of DescribeTrainingTasks."
  type        = string
  default     = "ai-online-tag-key"
}

variable "tag_value" {
  description = "Tag value used by the tag-filtered query of DescribeTrainingTasks."
  type        = string
  default     = "ai-online-tag-value"
}

variable "order" {
  description = "Sorting order of DescribeTrainingTasks: ASC or DESC (defaults to `ASC` for the ascending-order case)."
  type        = string
  default     = "ASC"
}

variable "order_field" {
  description = "Sorting field of DescribeTrainingTasks: CreateTime, UpdateTime or StartTime."
  type        = string
  default     = "CreateTime"
}
