# Online test of tencentcloud_cetcd_etcd_snapshot (cetcd v20220325).
#
# Only the credentials and the dependency resource id (instance_id, the etcd
# instance owning the snapshot) are injected at execution time; every other
# variable carries a usable default so the module plans with no manual input.
# No parameter value or secret is committed to this repository.

variable "region" {
  description = "Tencent Cloud region of the etcd instance that owns the snapshot (e.g. ap-guangzhou). Must match the region of instance_id."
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
# A snapshot can only be created under an existing etcd instance; this build
# of the provider exposes no resource able to create one, so the id of an
# existing instance (etcd-xxxxxxxx) must be filled in here.
# ---------------------------------------------------------------------------

variable "instance_id" {
  description = "ID of the etcd instance owning the snapshot (etcd-xxxxxxxx). Required: fill it in the 「01 执行前置」 step with an existing instance living in the same region."
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# Business parameters of the etcd snapshot under test (usable defaults).
# ---------------------------------------------------------------------------

variable "snapshot_name" {
  description = "Name of the etcd snapshot under test (unique per etcd instance). The default carries the task suffix so it never collides with an existing snapshot."
  type        = string
  default     = "ai-online-471906-snapshot"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]{0,62}$", var.snapshot_name))
    error_message = "snapshot_name must be 1-63 characters long and may only contain letters, digits, underscores and hyphens."
  }
}

variable "snapshot_name_renamed" {
  description = "New snapshot name applied by the ForceNew run: the cloud exposes no update API for snapshots, so changing the name must destroy and re-create the snapshot. Must differ from snapshot_name."
  type        = string
  default     = "ai-online-471906-snapshot-v2"
}

variable "backup_user" {
  description = "Optional backup user name sent by CreateEtcdSnapshot (a generated test value, not a real account)."
  type        = string
  default     = "ai-online-471906-user"
}

variable "backup_password" {
  description = "Optional backup password sent by CreateEtcdSnapshot (sensitive; a generated test value, not a real credential)."
  type        = string
  default     = "AiOnline471906Pass"
  sensitive   = true
}
