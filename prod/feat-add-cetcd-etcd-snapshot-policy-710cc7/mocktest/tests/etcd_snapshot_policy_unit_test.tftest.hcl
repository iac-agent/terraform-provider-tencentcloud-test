# Mock tests for the tencentcloud_cetcd_etcd_snapshot_policy resource (cetcd
# v20220325): CreateEtcdSnapshotPolicy write, DescribeEtcdSnapshotPolicies
# read (list matched by SnapshotPolicyName), ModifyEtcdSnapshotPolicy update,
# DeleteEtcdSnapshotPolicy delete. The state id is the composite
# `instance_id#snapshot_policy_name`.
#
# The overrides mock the DescribeEtcdSnapshotPolicies read-back item of each
# policy (Name + BackupSettings.{BackupInterval, MaxBackupCount, User,
# Password, CosBucketName}) with self-invented placeholder values. All
# attribute names and types come from the resource schema (authoritative
# data).

override_resource {
  target = tencentcloud_cetcd_etcd_snapshot_policy.full
  values = {
    id = "etcd-mock0001#tf-mock-policy-full"
    backup_settings = {
      backup_interval  = 86400
      max_backup_count = 7
      user             = "tf-mock-user"
      password         = "tf-mock-password"
      cos_bucket_name  = "tf-mock-bucket"
    }
  }
}

override_resource {
  target = tencentcloud_cetcd_etcd_snapshot_policy.minimal
  values = {
    id = "etcd-mock0002#tf-mock-policy-minimal"
    backup_settings = {
      backup_interval  = 3600
      max_backup_count = 3
      user             = "tf-mock-user-minimal"
      password         = null
      cos_bucket_name  = "tf-mock-bucket-minimal"
    }
  }
}

# Schema: only instance_id / snapshot_policy_name and the two Required leaves
# of backup_settings (backup_interval / max_backup_count) are mandatory; the
# Optional+Computed leaves (user / password / cos_bucket_name) may be omitted.
run "plan_minimal_required_only" {
  command = plan

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.minimal.instance_id == "etcd-mock0002" && tencentcloud_cetcd_etcd_snapshot_policy.minimal.snapshot_policy_name == "tf-mock-policy-minimal" && tencentcloud_cetcd_etcd_snapshot_policy.minimal.backup_settings.backup_interval == 3600 && tencentcloud_cetcd_etcd_snapshot_policy.minimal.backup_settings.max_backup_count == 3
    error_message = "minimal configuration with only the Required parameters should pass the provider schema check"
  }
}

# Schema: the full BackupSettings object (Required + Optional leaves) with
# variable-driven values is accepted by the provider schema.
run "plan_full_backup_settings" {
  command = plan

  variables {
    snapshot_policy_name = "tf-mock-policy-renamed"
    backup_interval      = 43200
    max_backup_count     = 14
    cos_bucket_name      = "tf-mock-bucket-plan"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.full.snapshot_policy_name == "tf-mock-policy-renamed" && tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.backup_interval == 43200 && tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.max_backup_count == 14 && tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.cos_bucket_name == "tf-mock-bucket-plan" && tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.user == "tf-mock-user"
    error_message = "full backup_settings configuration should pass the provider schema check with the given variable values"
  }
}

# Apply with the mocked DescribeEtcdSnapshotPolicies read-back: the
# configuration is accepted, the composite ids and the outputs / references
# resolve, and the Optional+Computed leaves omitted from the configuration
# are filled from the mocked read-back.
run "create_snapshot_policies" {
  command = apply

  assert {
    condition     = output.policy_ids == ["etcd-mock0001#tf-mock-policy-full", "etcd-mock0002#tf-mock-policy-minimal"]
    error_message = "policy_ids output should resolve both mocked composite ids, got: ${jsonencode(output.policy_ids)}"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.minimal.backup_settings.cos_bucket_name == "tf-mock-bucket-minimal" && tencentcloud_cetcd_etcd_snapshot_policy.minimal.backup_settings.password == null
    error_message = "the Optional+Computed leaves omitted from the minimal configuration should be filled from the mocked read-back (cos_bucket_name set, password null), got: cos_bucket_name=${tencentcloud_cetcd_etcd_snapshot_policy.minimal.backup_settings.cos_bucket_name}"
  }

  assert {
    condition     = output.policy_id_by_name["tf-mock-policy-minimal"] == "etcd-mock0002#tf-mock-policy-minimal" && length(output.policy_id_by_name) == 2
    error_message = "policy_id_by_name output should map both mocked policies by snapshot_policy_name"
  }

  assert {
    condition     = output.full_backup_settings.backup_interval == 86400 && output.full_backup_settings.max_backup_count == 7 && output.full_backup_settings.user == "tf-mock-user"
    error_message = "full_backup_settings output should expose the mocked backup_settings object, got: ${jsonencode(output.full_backup_settings)}"
  }
}

# Update (in place): changing the updatable backup_settings body is accepted
# by the provider schema; instance_id / snapshot_policy_name are
# RequiresReplace locators and stay untouched.
run "update_backup_settings_in_place" {
  command = apply

  variables {
    backup_interval  = 7200
    max_backup_count = 30
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.full.id == "etcd-mock0001#tf-mock-policy-full" && tencentcloud_cetcd_etcd_snapshot_policy.full.instance_id == "etcd-mock0001"
    error_message = "backup_settings update should keep the composite id (in-place update via ModifyEtcdSnapshotPolicy)"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.backup_interval == 7200 && tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.max_backup_count == 30
    error_message = "updated backup_interval / max_backup_count should be accepted by the provider schema, got: backup_interval=${tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.backup_interval} max_backup_count=${tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.max_backup_count}"
  }
}
