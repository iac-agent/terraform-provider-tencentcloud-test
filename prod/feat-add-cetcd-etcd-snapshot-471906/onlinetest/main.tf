provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Dependency: an existing etcd instance id filled in the 「01 执行前置」
  # step (__dep__instance_id -> TF_VAR_instance_id). A snapshot can only be
  # created under an already existing instance, which this test never
  # creates, modifies or deletes.
  instance_id = var.instance_id
}

# ---------------------------------------------------------------------------
# tencentcloud_cetcd_etcd_snapshot (cetcd v20220325):
#   Create -> CreateEtcdSnapshot (+ DescribeEtcdSnapshots read-back)
#   Read   -> DescribeEtcdSnapshots (list addressed by instance_id, item
#             matched by snapshot_name)
#   Update -> none on the cloud side: every configurable attribute is ForceNew
#   Delete -> DeleteEtcdSnapshot
#
# Resource id = instance_id#snapshot_name (parent first), built from the
# create inputs because CreateEtcdSnapshot returns no id of its own.
# Full parameter set (instance_id / snapshot_name Required, user / password
# Optional). No update API exists, so a snapshot_name change replaces the
# snapshot. The snapshot is destroyed by `terraform test` at the end of the
# run (DeleteEtcdSnapshot); the parent instance is never touched.
# ---------------------------------------------------------------------------

resource "tencentcloud_cetcd_etcd_snapshot" "example" {
  instance_id   = local.instance_id
  snapshot_name = var.snapshot_name
  user          = var.backup_user
  password      = var.backup_password

  lifecycle {
    precondition {
      condition     = can(regex("^etcd-[0-9A-Za-z]+$", local.instance_id))
      error_message = "instance_id must be provided (dependency field instance_id) with an existing etcd instance ID such as etcd-abcd1234."
    }

    precondition {
      condition     = var.snapshot_name != var.snapshot_name_renamed
      error_message = "snapshot_name_renamed must differ from snapshot_name so the ForceNew run block actually replaces the snapshot."
    }
  }
}
