provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_cetcd_etcd_snapshot_policy resource
# (cetcd v20220325):
#   Create -> CreateEtcdSnapshotPolicy (+ DescribeEtcdSnapshotPolicies read-back)
#   Read   -> DescribeEtcdSnapshotPolicies (list of the instance, matched by name)
#   Update -> ModifyEtcdSnapshotPolicy (+ read-back)
#   Delete -> DeleteEtcdSnapshotPolicy
#
# The resource id is the composite `instance_id#snapshot_policy_name`. The
# parent etcd instance is a dependency injected through `var.instance_id`
# (this provider build has no etcd instance resource, so it cannot be
# self-created); the guard below fails fast when the id is missing.
# The snapshot policy itself is free of charge (no snapshot is triggered by
# the test; the policy only schedules backups) and is destroyed by
# `terraform test` at the end of the run through DeleteEtcdSnapshotPolicy.

locals {
  policy_id = "${var.instance_id}#${var.snapshot_policy_name}"
}

resource "terraform_data" "dependency_guard" {
  input = var.instance_id

  lifecycle {
    precondition {
      condition     = var.instance_id != ""
      error_message = "instance_id must be filled in the dependency form: CreateEtcdSnapshotPolicy requires the id of an existing etcd instance (etcd-xxxxxxxx) owned by the execution credentials."
    }
  }
}

# Minimal-but-complete configuration: the two Required locators plus the two
# Required leaves of backup_settings. The Optional+Computed leaves (user /
# password / cos_bucket_name) are omitted except cos_bucket_name, which is
# bound to an empty variable so the configuration stays identical across runs.
resource "tencentcloud_cetcd_etcd_snapshot_policy" "example" {
  instance_id          = var.instance_id
  snapshot_policy_name = var.snapshot_policy_name

  backup_settings = {
    backup_interval  = var.backup_interval
    max_backup_count = var.max_backup_count
    cos_bucket_name  = var.cos_bucket_name != "" ? var.cos_bucket_name : null
  }
}

# Non-sensitive read-back values (password is Sensitive in the provider
# schema and cannot be exposed through a root output).
output "policy_id" {
  description = "Composite id (instance_id#snapshot_policy_name) of the snapshot policy."
  value       = tencentcloud_cetcd_etcd_snapshot_policy.example.id
}

output "backup_settings" {
  description = "Non-sensitive backup settings of the policy as read back from the cloud."
  value = {
    backup_interval  = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.backup_interval
    max_backup_count = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.max_backup_count
    user             = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.user
    cos_bucket_name  = tencentcloud_cetcd_etcd_snapshot_policy.example.backup_settings.cos_bucket_name
  }
}
