variable "region" {
  description = "Tencent Cloud region (CSIP is a global security product; the region only selects the access endpoint, e.g. ap-guangzhou). Safe default: ap-guangzhou."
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

# ---------------------------------------------------------------------------
# Business parameters of tencentcloud_csip_log_analysis_store_region.
# Every required argument carries a ready-to-use valid default so no user
# input is needed (the front-end renders no parameter input form).
#
# NOTE ON ACCOUNT-LEVEL SIDE EFFECT: this resource is an account-level
# singleton configuration. Applying it OVERWRITES the current account's CSIP
# log analysis store region, and destroying the resource only removes it from
# state (the cloud-side configuration stays at the last applied value). Run
# the online test only on an account whose log analysis store region may be
# changed.
# ---------------------------------------------------------------------------

variable "store_region" {
  description = "Storage region of the CSIP log analysis store configuration applied by the create run block, e.g. ap-guangzhou."
  type        = string
  default     = "ap-guangzhou"

  validation {
    condition     = can(regex("^ap-[a-z0-9-]+$", var.store_region))
    error_message = "store_region must be a region id like ap-guangzhou."
  }
}

variable "update_store_region" {
  description = "Storage region the update run block re-applies to exercise the in-place update path of ModifyLogAnalysisStoreRegion, e.g. ap-shanghai. Must differ from var.store_region."
  type        = string
  default     = "ap-shanghai"

  validation {
    condition     = can(regex("^ap-[a-z0-9-]+$", var.update_store_region)) && var.update_store_region != var.store_region
    error_message = "update_store_region must be a region id like ap-shanghai and must differ from store_region."
  }
}

variable "clean_history_log" {
  description = "Whether to clear historical log data. MUST stay false in this test: setting it to true would delete the historical analysis data of the executing account."
  type        = bool
  default     = false
}
