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

variable "ti_project_id" {
  description = "TI workspace id passed into the query."
  type        = string
  default     = "ti-project-mock0001"
}

variable "filter_task_id" {
  description = "Training task id used as a filter value."
  type        = string
  default     = "train-mock0001"
}

variable "tag_key" {
  description = "Tag key used by tag_filters."
  type        = string
  default     = "env"
}

variable "tag_value" {
  description = "Tag value used by tag_filters."
  type        = string
  default     = "mock"
}
