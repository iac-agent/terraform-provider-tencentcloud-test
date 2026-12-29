# Online test of tencentcloud_cetcd_etcd_snapshot_policy (cetcd v20220325).
#
# Only the credentials and the dependency resource id (instance_id) are
# injected at execution time; every other variable carries a usable default
# so the module plans with no manual input. No parameter value or secret is
# committed to this repository.

variable "region" {
  description = "Tencent Cloud region of the dependency etcd instance (e.g. ap-guangzhou). CETCD v20220325 must be available there. Change it only together with instance_id."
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
# Dependency resource id (page 「01 执行前置」, injected as __dep__instance_id).
# This provider build exposes no tencentcloud_cetcd_etcd_instance resource, so
# the parent etcd instance cannot be self-created by the test and its id MUST
# be filled in; the guard in main.tf fails fast when it is empty.
# ---------------------------------------------------------------------------

variable "instance_id" {
  description = "ID of an existing CETCD (Cloud Native etcd) instance (format etcd-xxxxxxxx) owned by the execution credentials. Every snapshot policy is created under an etcd instance (InstanceId is the locator of Create / Describe / Modify / DeleteEtcdSnapshotPolicy); this provider build has no etcd instance resource, so the id must be filled in the dependency form."
  type        = string
  default     = ""

  validation {
    condition     = var.instance_id == "" || can(regex("^etcd-[0-9A-Za-z]+$", var.instance_id))
    error_message = "instance_id must be an etcd instance id in the format etcd-xxxxxxxx (or empty before the dependency form is filled)."
  }
}

# ---------------------------------------------------------------------------
# Business parameters of the snapshot policy under test (usable defaults).
# ---------------------------------------------------------------------------

variable "snapshot_policy_name" {
  description = "Name of the snapshot policy under test. Unique per task (ai-online-<task id suffix>); it is the second segment of the composite resource id (instance_id#snapshot_policy_name) and must not collide with an existing policy of the dependency instance."
  type        = string
  default     = "ai-online-U6ZTED-policy"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-_]{0,61}$", var.snapshot_policy_name))
    error_message = "snapshot_policy_name must be 1-62 characters long and may only contain letters, digits, hyphens and underscores."
  }
}

variable "backup_interval" {
  description = "Backup interval in seconds written by the create run (CreateEtcdSnapshotPolicy BackupSettings.BackupInterval)."
  type        = number
  default     = 86400

  validation {
    condition     = var.backup_interval >= 60
    error_message = "backup_interval must be at least 60 seconds."
  }
}

variable "backup_interval_updated" {
  description = "New backup interval in seconds applied by the update run through ModifyEtcdSnapshotPolicy. Must differ from backup_interval."
  type        = number
  default     = 43200

  validation {
    condition     = var.backup_interval_updated >= 60 && var.backup_interval_updated != var.backup_interval
    error_message = "backup_interval_updated must be at least 60 seconds and differ from backup_interval."
  }
}

variable "max_backup_count" {
  description = "Maximum number of snapshots kept by the policy (BackupSettings.MaxBackupCount) written by the create run."
  type        = number
  default     = 7

  validation {
    condition     = var.max_backup_count >= 1
    error_message = "max_backup_count must be at least 1."
  }
}

variable "max_backup_count_updated" {
  description = "New maximum number of snapshots applied by the update run through ModifyEtcdSnapshotPolicy. Must differ from max_backup_count."
  type        = number
  default     = 3

  validation {
    condition     = var.max_backup_count_updated >= 1 && var.max_backup_count_updated != var.max_backup_count
    error_message = "max_backup_count_updated must be at least 1 and differ from max_backup_count."
  }
}

variable "cos_bucket_name" {
  description = "Optional COS bucket name attached to the policy (BackupSettings.CosBucketName). Kept empty: the test does not create or reference any COS bucket, so the Optional+Computed leaf is filled by the read-back of the real cloud value."
  type        = string
  default     = ""
}
