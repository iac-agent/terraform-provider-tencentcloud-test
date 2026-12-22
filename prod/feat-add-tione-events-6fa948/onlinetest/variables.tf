variable "region" {
  description = "Tencent Cloud region used to query TI-ONE events, e.g. `ap-guangzhou`."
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
  description = "TI-ONE service type for DescribeEvents: TRAIN / NOTEBOOK / INFER / BATCH."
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
  default     = "ai-online-6fa948-inst"
}

variable "start_time" {
  description = "Event query start time in RFC3339 format (not set -> cloud defaults to one day ago)."
  type        = string
  default     = null
}

variable "end_time" {
  description = "Event query end time in RFC3339 format (not set -> cloud defaults to now)."
  type        = string
  default     = null
}

variable "order" {
  description = "Event sort direction: ASC or DESC."
  type        = string
  default     = "DESC"

  validation {
    condition     = var.order == null ? true : contains(["ASC", "DESC"], var.order)
    error_message = "order must be ASC or DESC."
  }
}

variable "order_field" {
  description = "Field to sort events by: FirstTimestamp or LastTimestamp."
  type        = string
  default     = "LastTimestamp"

  validation {
    condition     = var.order_field == null ? true : contains(["FirstTimestamp", "LastTimestamp"], var.order_field)
    error_message = "order_field must be FirstTimestamp or LastTimestamp."
  }
}

variable "filter_name" {
  description = "Event filter field name: ResourceKind or Type."
  type        = string
  default     = "Type"
}

variable "filter_value" {
  description = "Event filter field value; e.g. Normal / Warning for filter_name = Type, Pod for ResourceKind."
  type        = string
  default     = "Normal"
}
