variable "region" {
  description = "Tencent Cloud region (TEO is a global service; the value is only used as the provider region)."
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

# --- dependency: an existing TEO zone (site) id under the executing account ---
# The user must fill this in the "01 执行前置" step; it is injected as
# TF_VAR_zone_id. TEO zone creation requires owning and verifying a domain, so
# the zone id is taken from an existing zone instead of being self-created in
# the test config.

variable "zone_id" {
  description = "ID of an existing TEO zone (site, e.g. zone-2fupw9gzme) under the executing account, to which the created log store belongs."
  type        = string
}

# --- business parameters: auto-generated defaults, no user input needed ---

variable "log_type" {
  description = "Log type of the created log store. Valid values: l7-access-logs, web-attack."
  type        = string
  default     = "l7-access-logs"
}

variable "area" {
  description = "Data region of the created log store. Valid values: mainland, overseas."
  type        = string
  default     = "mainland"
}

variable "retention_days" {
  description = "Retention period (days) of the created log store. Valid values: 31, 183, 365."
  type        = number
  default     = 31
}

variable "retention_days_updated" {
  description = "New retention period (days) used by the update run block to exercise ModifyLogStore in place. Valid values: 31, 183, 365."
  type        = number
  default     = 183
}
