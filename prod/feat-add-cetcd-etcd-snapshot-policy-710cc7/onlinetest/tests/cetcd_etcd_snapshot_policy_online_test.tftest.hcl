# Online tests for the tencentcloud_cetcd_etcd_snapshot_policy resource
# (CreateEtcdSnapshotPolicy / DescribeEtcdSnapshotPolicies /
# ModifyEtcdSnapshotPolicy / DeleteEtcdSnapshotPolicy, cetcd v20220325).
#
# No override_resource / mock values are used: every run applies against the
# real cloud API and every assert checks the actual DescribeEtcdSnapshotPolicies
# read-back of the policy written by CreateEtcdSnapshotPolicy.
#
# The dependency etcd instance id is injected through the dependency variable
# `instance_id` (TF_VAR_instance_id). The snapshot policy is created by the
# first run and destroyed by `terraform test` at the end (DeleteEtcdSnapshotPolicy),
# so nothing is left behind and no existing resource other than the parent
# instance is referenced.

# 1. Create: Required arguments (instance_id, snapshot_policy_name,
#    backup_settings.backup_interval, backup_settings.max_backup_count) with
#    the Optional+Computed leaves omitted; the cloud read-back fills them.
run "create_snapshot_policy" {
  command = apply

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.id == "${var.instance_id}#${var.snapshot_policy_name}"
    error_message = "id should be the composite instance_id#snapshot_policy_name, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.instance_id == var.instance_id
    error_message = "instance_id should be preserved in state as configured, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.instance_id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.snapshot_policy_name == var.snapshot_policy_name
    error_message = "snapshot_policy_name should be preserved in state as configured, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.snapshot_policy_name}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.backup_interval == var.backup_interval
    error_message = "backup_settings.backup_interval should be read back as ${var.backup_interval}, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.backup_interval}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.max_backup_count == var.max_backup_count
    error_message = "backup_settings.max_backup_count should be read back as ${var.max_backup_count}, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.max_backup_count}"
  }

  # Optional+Computed leaves omitted from the configuration must be resolved to
  # a known value (cloud value or null), never left unknown after apply.
  assert {
    condition     = !tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.user.is_unknown
    error_message = "backup_settings.user must be resolved to a known value after the create read-back"
  }

  assert {
    condition     = !tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.password.is_unknown
    error_message = "backup_settings.password must be resolved to a known value after the create read-back"
  }

  assert {
    condition     = !tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.cos_bucket_name.is_unknown
    error_message = "backup_settings.cos_bucket_name must be resolved to a known value after the create read-back"
  }

  assert {
    condition     = output.policy_id == "${var.instance_id}#${var.snapshot_policy_name}"
    error_message = "output policy_id should equal the composite resource id, got: ${output.policy_id}"
  }
}

# 2. Update (in place): backup_interval and max_backup_count change through
#    ModifyEtcdSnapshotPolicy; the composite id must survive (no replacement,
#    both locators unchanged) and the new values must be read back from the cloud.
run "update_snapshot_policy_backup_settings" {
  command = apply

  variables {
    backup_interval  = var.backup_interval_updated
    max_backup_count = var.max_backup_count_updated
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.id == "${var.instance_id}#${var.snapshot_policy_name}"
    error_message = "the update must be in place and keep the same composite id, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.instance_id == var.instance_id && tencentcloud_cetcd_etcd_snapshot_policy.example.snapshot_policy_name == var.snapshot_policy_name
    error_message = "the update must keep instance_id / snapshot_policy_name unchanged, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.instance_id}#${tencentcloud_cetcd_etcd_snapshot_policy.example.snapshot_policy_name}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.backup_interval == var.backup_interval_updated
    error_message = "backup_interval should be updated through ModifyEtcdSnapshotPolicy and read back as ${var.backup_interval_updated}, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.backup_interval}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.max_backup_count == var.max_backup_count_updated
    error_message = "max_backup_count should be updated through ModifyEtcdSnapshotPolicy and read back as ${var.max_backup_count_updated}, got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.max_backup_count}"
  }

  assert {
    condition     = output.backup_settings.backup_interval == var.backup_interval_updated && output.backup_settings.max_backup_count == var.max_backup_count_updated
    error_message = "output backup_settings should reflect the updated values, got: ${jsonencode(output.backup_settings)}"
  }
}

# 3. Idempotency: re-planning with the final configuration must report no
#    change on the managed snapshot policy (the Optional+Computed leaves the
#    configuration does not set must be filled from the cloud, not stay
#    unknown / drifted; the Required leaves must match the cloud read-back).
run "plan_no_changes" {
  command = plan

  variables {
    backup_interval  = var.backup_interval_updated
    max_backup_count = var.max_backup_count_updated
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.id == "${var.instance_id}#${var.snapshot_policy_name}"
    error_message = "re-plan must keep the existing snapshot policy id (no replacement), got: ${tencentcloud_cetcd_etcd_snapshot_policy.example.id}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.backup_interval == var.backup_interval_updated && tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.max_backup_count == var.max_backup_count_updated
    error_message = "after refresh backup_settings should still be the updated values, got: ${jsonencode(tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings)}"
  }
}
