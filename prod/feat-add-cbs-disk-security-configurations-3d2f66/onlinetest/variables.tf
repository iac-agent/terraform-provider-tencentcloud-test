variable "region" {
  description = "Tencent Cloud region where the account-level CBS disk security configuration lives (e.g. ap-guangzhou). The resource state id is this region value."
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
# Business parameters of tencentcloud_cbs_disk_security_configuration
# (account-level CBS disk security configuration, config form B global
# singleton). Every parameter carries a ready-to-use valid default so the
# test needs no user input.
# ---------------------------------------------------------------------------
variable "bind_auto_snapshot_policy" {
  description = "Availability zones that bind the periodic snapshot policy by default (list of zone names, e.g. [\"ap-guangzhou-3\"])."
  type        = list(string)
  default     = ["ap-guangzhou-3"]

  validation {
    condition     = length(var.bind_auto_snapshot_policy) > 0
    error_message = "bind_auto_snapshot_policy must contain at least one availability zone name."
  }
}

variable "backup_delete_disk" {
  description = "Availability zones where snapshots are backed up by default when a disk is passively destroyed (list of zone names, e.g. [\"ap-guangzhou-4\"])."
  type        = list(string)
  default     = ["ap-guangzhou-4"]

  validation {
    condition     = length(var.backup_delete_disk) > 0
    error_message = "backup_delete_disk must contain at least one availability zone name."
  }
}

variable "bind_auto_snapshot_policy_updated" {
  description = "Updated availability zones for bind_auto_snapshot_policy, used by the in-place update run block."
  type        = list(string)
  default     = ["ap-guangzhou-3", "ap-guangzhou-4"]

  validation {
    condition     = length(var.bind_auto_snapshot_policy_updated) > 0
    error_message = "bind_auto_snapshot_policy_updated must contain at least one availability zone name."
  }
}

variable "backup_delete_disk_updated" {
  description = "Updated availability zones for backup_delete_disk, used by the in-place update run block."
  type        = list(string)
  default     = ["ap-guangzhou-3"]

  validation {
    condition     = length(var.backup_delete_disk_updated) > 0
    error_message = "backup_delete_disk_updated must contain at least one availability zone name."
  }
}
