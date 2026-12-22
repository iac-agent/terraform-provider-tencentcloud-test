variable "region" {
  description = "Tencent Cloud region used to query TI-ONE logs, e.g. `ap-guangzhou`."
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

variable "service" {
  description = "TI-ONE service type for DescribeLogs: TRAIN / NOTEBOOK / INFER / BATCH."
  type        = string
  default     = "TRAIN"

  validation {
    condition     = contains(["TRAIN", "NOTEBOOK", "INFER", "BATCH"], var.service)
    error_message = "service must be one of TRAIN, NOTEBOOK, INFER, BATCH."
  }
}

variable "ti_project_id" {
  description = "TI workspace ID; `0` is the default workspace."
  type        = string
  default     = "0"
}

variable "start_time" {
  description = "Log query start time in RFC3339 format."
  type        = string
  default     = "2024-11-14T16:00:00+08:00"
}

variable "end_time" {
  description = "Log query end time in RFC3339 format."
  type        = string
  default     = "2024-11-14T17:00:00+08:00"
}

variable "service_id" {
  description = "Service instance ID corresponding to the service type (generated test value)."
  type        = string
  default     = "ai-online-11d48e-inst"
}

variable "pod_name" {
  description = "Pod name to query, supports trailing wildcard `*` (generated test value)."
  type        = string
  default     = "ai-online-11d48e*"
}

variable "order" {
  description = "Log sort direction: ASC or DESC."
  type        = string
  default     = "DESC"

  validation {
    condition     = contains(["ASC", "DESC"], var.order)
    error_message = "order must be ASC or DESC."
  }
}

variable "order_field" {
  description = "Field to sort logs by; only Timestamp is supported."
  type        = string
  default     = "Timestamp"
}

variable "log_stream" {
  description = "Log category: stdout or stderr."
  type        = string
  default     = "stdout"

  validation {
    condition     = contains(["stdout", "stderr"], var.log_stream)
    error_message = "log_stream must be stdout or stderr."
  }
}

variable "filter_keyword" {
  description = "Keyword used in the `Key` filter of DescribeLogs (generated test value)."
  type        = string
  default     = "ai-online-11d48e"
}
