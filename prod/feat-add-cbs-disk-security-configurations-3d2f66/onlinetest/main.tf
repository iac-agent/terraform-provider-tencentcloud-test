provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for tencentcloud_cbs_disk_security_configuration
# (DescribeDiskSecurityConfigurations read + ModifyDiskSecurityConfigurations
# write + DeleteDiskSecurityConfigurations delete, cbs v20170312, framework
# config form B: account-level global singleton, state id = region).
#
# NOTE: this is an account-level singleton configuration. Applying the test
# overwrites the account's CBS disk security configuration with the values
# below, and destroying the resource clears both configuration items through
# DeleteDiskSecurityConfigurations. Both configuration items are Optional and
# mutable (no ForceNew), so the second run block updates them in place.
resource "tencentcloud_cbs_disk_security_configuration" "example" {
  bind_auto_snapshot_policy = toset(var.bind_auto_snapshot_policy)
  backup_delete_disk        = toset(var.backup_delete_disk)

  lifecycle {
    precondition {
      condition     = length(var.bind_auto_snapshot_policy) > 0 && length(var.backup_delete_disk) > 0
      error_message = "bind_auto_snapshot_policy and backup_delete_disk must both be non-empty availability zone lists."
    }
  }
}

output "disk_security_configuration_id" {
  description = "State id of the account-level CBS disk security configuration (equals var.region)."
  value       = tencentcloud_cbs_disk_security_configuration.example.id
}

output "disk_security_configuration_bind" {
  description = "Read-back bind_auto_snapshot_policy of the account-level CBS disk security configuration."
  value       = tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy
}

output "disk_security_configuration_backup" {
  description = "Read-back backup_delete_disk of the account-level CBS disk security configuration."
  value       = tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk
}
