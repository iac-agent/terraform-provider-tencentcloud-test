variable "region" {
  description = "Tencent Cloud region where the CSIP log analysis access sync configuration is managed (CSIP v20221121 must be available in this region)."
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

variable "sync_mode" {
  description = "Sync mode passed to SyncLogAnalysisAccessConfig. Defaults to 2 (the value used by the API documentation example); the update run block overrides it to 1."
  type        = number
  default     = 2
}

variable "target_app_ids" {
  description = "Target account AppIDs the log analysis access configuration is synced to, e.g. [251308491]. Leave empty (default) to use the AppID of the account that owns the executing credentials (derived from data.tencentcloud_user_info)."
  type        = list(number)
  default     = []
}
