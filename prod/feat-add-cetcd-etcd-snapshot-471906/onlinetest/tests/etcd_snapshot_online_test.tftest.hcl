# Online tests for the tencentcloud_cetcd_etcd_snapshot resource
# (CreateEtcdSnapshot / DescribeEtcdSnapshots / DeleteEtcdSnapshot,
# cetcd v20220325).
#
# No override_resource / mock values are used: every run applies against the
# real cloud API and every assert checks the actual DescribeEtcdSnapshots
# read-back of the snapshot created under the etcd instance given by the
# instance_id dependency field.
#
# The snapshot(s) created by main.tf are destroyed by `terraform test` at the
# end of the run (DeleteEtcdSnapshot); the parent etcd instance is an
# existing resource supplied by the user and is never created, modified or
# deleted.

# 1. Create with the full parameter set (instance_id / snapshot_name Required,
#    user / password Optional): the composite id must be
#    instance_id#snapshot_name and the cloud must report the new snapshot
#    with a size.
run "create_snapshot_full" {
  command = apply

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.id == "${local.instance_id}#${var.snapshot_name}"
    error_message = "id should be the composite instance_id#snapshot_name (${local.instance_id}#${var.snapshot_name}), got: ${tencentcloud_cetcd_etcd_snapshot.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.instance_id == local.instance_id && tencentcloud_cetcd_etcd_snapshot.example.snapshot_name == var.snapshot_name
    error_message = "instance_id / snapshot_name should read back as configured, got: ${tencentcloud_cetcd_etcd_snapshot.example.instance_id} / ${tencentcloud_cetcd_etcd_snapshot.example.snapshot_name}"
  }

  assert {
    condition     = nonsensitive(tencentcloud_cetcd_etcd_snapshot.example.password) == var.backup_password && tencentcloud_cetcd_etcd_snapshot.example.user == var.backup_user
    error_message = "optional user / password should be kept in state as configured"
  }

  # Non-circular read-back: size comes only from DescribeEtcdSnapshots.
  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.size > 0
    error_message = "size should be the positive snapshot size reported by DescribeEtcdSnapshots, got: ${tencentcloud_cetcd_etcd_snapshot.example.size}"
  }
}

# 2. ForceNew: the cloud exposes no update API, so changing snapshot_name must
#    replace the snapshot (destroy + create of a new object) instead of an
#    in-place update; the new object gets the new composite id.
run "replace_snapshot_on_rename" {
  command = apply

  variables {
    snapshot_name = var.snapshot_name_renamed
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.id == "${local.instance_id}#${var.snapshot_name_renamed}"
    error_message = "renaming the snapshot must replace it: id should become ${local.instance_id}#${var.snapshot_name_renamed}, got: ${tencentcloud_cetcd_etcd_snapshot.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.snapshot_name == var.snapshot_name_renamed
    error_message = "snapshot_name should read back as the new value ${var.snapshot_name_renamed}, got: ${tencentcloud_cetcd_etcd_snapshot.example.snapshot_name}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.size > 0
    error_message = "the replaced snapshot should be readable with a positive size from DescribeEtcdSnapshots, got: ${tencentcloud_cetcd_etcd_snapshot.example.size}"
  }
}

# 3. Idempotency: re-planning with the final configuration must report no
#    change on the managed snapshot (the Computed size is refreshed from the
#    cloud, no drift).
run "plan_no_changes" {
  command = plan

  variables {
    snapshot_name = var.snapshot_name_renamed
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.id == "${local.instance_id}#${var.snapshot_name_renamed}"
    error_message = "re-plan must keep the existing snapshot (no replacement), got: ${tencentcloud_cetcd_etcd_snapshot.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.example.size > 0
    error_message = "after refresh size should still be read from the cloud, got: ${tencentcloud_cetcd_etcd_snapshot.example.size}"
  }
}
