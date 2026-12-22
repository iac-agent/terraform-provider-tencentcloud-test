variable "region" {
  description = "Tencent Cloud region used to create TI-ONE log export tasks, e.g. `ap-guangzhou`."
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

variable "service" {
  description = "TI-ONE service type of the exported logs: TRAIN / NOTEBOOK / INFER / BATCH."
  type        = string
  default     = "TRAIN"

  validation {
    condition     = var.service == null ? true : contains(["TRAIN", "NOTEBOOK", "INFER", "BATCH"], var.service)
    error_message = "service must be one of TRAIN, NOTEBOOK, INFER, BATCH."
  }
}

variable "ti_project_id" {
  description = "TI workspace ID; `0` is the default workspace."
  type        = string
  default     = "0"
}

variable "service_id" {
  description = "Service instance ID corresponding to the service type (generated test value)."
  type        = string
  default     = "ai-online-0b19b0-inst"
}

variable "start_time" {
  description = "Log query start time in RFC3339 format (must be set together with end_time)."
  type        = string
  default     = "2024-11-14T16:00:00+08:00"
}

variable "end_time" {
  description = "Log query end time in RFC3339 format (must be set together with start_time)."
  type        = string
  default     = "2024-11-14T17:00:00+08:00"
}

variable "format" {
  description = "Exported log data format: csv or json."
  type        = string
  default     = "csv"

  validation {
    condition     = var.format == null ? true : contains(["csv", "json"], var.format)
    error_message = "format must be one of csv, json."
  }
}

variable "pod_name" {
  description = "Pod name of the exported logs; a trailing wildcard `*` is supported (generated test value)."
  type        = string
  default     = "ai-online-0b19b0*"
}

variable "job_category" {
  description = "Category of the task (generated test value)."
  type        = string
  default     = "FullManagedJob"
}

variable "instance_type" {
  description = "Type of the instance (generated test value)."
  type        = string
  default     = "INFER"
}

variable "instance_id" {
  description = "Instance ID to query (generated test value)."
  type        = string
  default     = "ms-ai-online-0b19b0-1"
}

variable "type" {
  description = "Log type: PLATFORM_INIT / PLATFORM_SANITY_CHECK / USER."
  type        = string
  default     = "USER"

  validation {
    condition     = var.type == null ? true : contains(["PLATFORM_INIT", "PLATFORM_SANITY_CHECK", "USER"], var.type)
    error_message = "type must be one of PLATFORM_INIT, PLATFORM_SANITY_CHECK, USER."
  }
}
