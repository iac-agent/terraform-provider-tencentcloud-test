variable "region" {
  description = "Tencent Cloud region (Config v20220802 must be available there). Safe default: ap-guangzhou."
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
# Dependency resource id. Optional: when left empty (default) the test creates
# the account group (aggregator) itself and destroys it at the end of the run.
# Supplying an existing id from the "01 execution prerequisites" dependency
# area replaces the self-created object so nothing extra is created.
# ---------------------------------------------------------------------------
variable "account_group_id" {
  description = "Optional id of an existing Config account group (aggregator, format ca-xxxxxxxx) used as the AccountGroupId of the query. Leave empty (default) to let the test create and destroy its own account group."
  type        = string
  default     = null

  validation {
    condition     = var.account_group_id == null || trimspace(var.account_group_id) == "" || can(regex("^ca-[a-z0-9]+$", var.account_group_id))
    error_message = "account_group_id must look like ca-xxxxxxxx when provided, or be left empty."
  }
}

# ---------------------------------------------------------------------------
# Business parameters (usable defaults, no manual input needed).
# ---------------------------------------------------------------------------
variable "name_prefix" {
  description = "Name prefix of the Config account group created by this test; a fixed -tfagentflow suffix is appended so nothing can collide with existing cloud resources, e.g. ai-online-382d2a."
  type        = string
  default     = "ai-online-382d2a"

  validation {
    condition     = length(trimspace(var.name_prefix)) > 0
    error_message = "name_prefix must not be empty."
  }
}

variable "owner_uin" {
  description = "Creator UIN of the account group (aggregator). Optional: leave empty to use the OwnerUIN of the execution credentials (data.tencentcloud_user_info)."
  type        = string
  default     = null
}
