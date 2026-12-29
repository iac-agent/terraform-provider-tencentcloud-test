provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: every CreateEtcdSnapshotPolicy input parameter of the
# authoritative data is exercised: InstanceId, SnapshotPolicyName and the
# BackupSettings object (BackupInterval / MaxBackupCount Required, User /
# Password / CosBucketName optional). Create calls CreateEtcdSnapshotPolicy,
# read calls DescribeEtcdSnapshotPolicies, update calls
# ModifyEtcdSnapshotPolicy, delete calls DeleteEtcdSnapshotPolicy. The
# resource id is the composite `instance_id#snapshot_policy_name`.
resource "tencentcloud_cetcd_etcd_snapshot_policy" "full" {
  instance_id         = var.instance_id
  snapshot_policy_name = var.snapshot_policy_name

  backup_settings = {
    backup_interval  = var.backup_interval
    max_backup_count = var.max_backup_count
    user             = "tf-mock-user"
    password         = "tf-mock-password"
    cos_bucket_name  = var.cos_bucket_name
  }
}

# Minimal configuration: only the Required parameters (instance_id,
# snapshot_policy_name, backup_settings.backup_interval and
# backup_settings.max_backup_count). The Optional+Computed leaves (user /
# password / cos_bucket_name) are omitted and filled from the mocked
# read-back.
resource "tencentcloud_cetcd_etcd_snapshot_policy" "minimal" {
  instance_id         = "etcd-mock0002"
  snapshot_policy_name = "tf-mock-policy-minimal"

  backup_settings = {
    backup_interval  = 3600
    max_backup_count = 3
  }
}

output "policy_ids" {
  description = "Composite ids (instance_id#snapshot_policy_name) of the mocked snapshot policies."
  value = [
    tencentcloud_cetcd_etcd_snapshot_policy.full.id,
    tencentcloud_cetcd_etcd_snapshot_policy.minimal.id,
  ]
}

# Only the non-sensitive leaves are exposed: `password` is Sensitive in the
# provider schema and a root output carrying it is rejected by Terraform.
output "full_backup_settings" {
  description = "Non-sensitive backup settings of the 'full' policy as reported by the mocked read-back."
  value = {
    backup_interval = tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.backup_interval
    max_backup_count = tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.max_backup_count
    user            = tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.user
    cos_bucket_name = tencentcloud_cetcd_etcd_snapshot_policy.full.backup_settings.cos_bucket_name
  }
}

output "policy_id_by_name" {
  description = "Lookup snapshot_policy_name -> id over the mocked policies."
  value = {
    for p in [tencentcloud_cetcd_etcd_snapshot_policy.full, tencentcloud_cetcd_etcd_snapshot_policy.minimal] : p.snapshot_policy_name => p.id
  }
}
