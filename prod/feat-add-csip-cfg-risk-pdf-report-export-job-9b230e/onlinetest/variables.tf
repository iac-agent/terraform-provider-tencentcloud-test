variable "region" {
  description = "Tencent Cloud region (CSIP is a global security product; the region only selects the access endpoint)."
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

variable "standard_id" {
  description = "Compliance standard ID to export the configuration risk PDF report for (e.g. 100646 or another standard ID visible in 安全运营中心-合规管理 of the executing account)."
  type        = number
}

# Optional filter/pagination/sorting inputs of CreateCFGRiskPDFReportExportJob.
# All default to null (omitted); the full-config run block sets them.

variable "member_id" {
  description = "Member IDs of the organization account (optional; omit for self account)."
  type        = list(string)
  default     = null
}

variable "filters" {
  description = "Filter conditions of the export job. Default filters the report content to all documented execution-result statuses (semantically neutral); override or set null at execution time if needed."
  type = list(object({
    name        = optional(string)
    values      = optional(list(string))
    exact_match = optional(string)
  }))
  default = [
    {
      name        = "Status"
      values      = ["SUCCESS", "FAILED", "USER_CANCELED", "CHECKING"]
      exact_match = "1"
    },
  ]
}

variable "limit" {
  description = "Page size (optional)."
  type        = number
  default     = 10
}

variable "offset" {
  description = "Offset (optional)."
  type        = number
  default     = 0
}

variable "order" {
  description = "Sort type, e.g. DESC (optional)."
  type        = string
  default     = null
}

variable "by" {
  description = "Sort field, e.g. RiskCount (optional)."
  type        = string
  default     = null
}

variable "asset_tag_ids" {
  description = "Asset tag IDs (optional)."
  type        = list(number)
  default     = null
}

variable "invoke_timeout" {
  description = "Timeout for the invoke operation, e.g. 15m. Limits how long the action waits for the asynchronous export job to complete."
  type        = string
  default     = "15m"
}
