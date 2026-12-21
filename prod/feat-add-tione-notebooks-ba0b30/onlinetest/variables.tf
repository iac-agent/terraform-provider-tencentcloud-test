variable "region" {
  description = "Tencent Cloud region used to query the TI-ONE notebook list, e.g. `ap-guangzhou`."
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

variable "notebook_status_filter" {
  description = "Value of the `Status` filter of DescribeNotebooks used by the filtered query run; must be one of the documented notebook statuses: `Starting`, `Running`, `Stopped`, `Stopping`, `Failed`, `SubmitFailed`."
  type        = string
  default     = "Running"
}
