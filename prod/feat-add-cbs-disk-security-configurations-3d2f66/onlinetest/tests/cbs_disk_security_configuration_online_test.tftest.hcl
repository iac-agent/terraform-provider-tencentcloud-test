# Online tests for the tencentcloud_cbs_disk_security_configuration resource
# (DescribeDiskSecurityConfigurations read + ModifyDiskSecurityConfigurations
# write, used by both Create and Update + DeleteDiskSecurityConfigurations
# delete, cbs v20170312, framework config form B: account-level global
# singleton, state id = region).
#
# No override_resource / mock values are used: every run block talks to the
# REAL cloud API and asserts the values returned/stored by the real account
# configuration.
#
# The resource is an account-level singleton: the apply overwrites the
# account's CBS disk security configuration, and terraform test destroys the
# resource at the end of the file through DeleteDiskSecurityConfigurations,
# which clears both configuration items. Nothing is created in the account, so
# the test leaves no orphaned resource.

run "create_disk_security_configuration" {
  command = apply

  # --- identity returned by the write path (config form B: id = region) ---
  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.id != null && tencentcloud_cbs_disk_security_configuration.example.id != ""
    error_message = "id should be a non-empty region string after the real cloud apply, got: ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.id)}"
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.id == var.region
    error_message = "the state id of the global singleton config should equal the configured region ${var.region}, got: ${tencentcloud_cbs_disk_security_configuration.example.id}"
  }

  assert {
    condition     = output.disk_security_configuration_id == var.region
    error_message = "the output referencing the resource id should resolve to ${var.region}, got: ${output.disk_security_configuration_id}"
  }

  # --- configured Optional+Computed sets are persisted and read back ---
  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy == toset(var.bind_auto_snapshot_policy)
    error_message = "bind_auto_snapshot_policy should equal the configured zones ${jsonencode(var.bind_auto_snapshot_policy)}, got: ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy)}"
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk == toset(var.backup_delete_disk)
    error_message = "backup_delete_disk should equal the configured zones ${jsonencode(var.backup_delete_disk)}, got: ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk)}"
  }

  assert {
    condition     = output.disk_security_configuration_bind == toset(var.bind_auto_snapshot_policy) && output.disk_security_configuration_backup == toset(var.backup_delete_disk)
    error_message = "outputs referencing the configured sets should resolve to ${jsonencode(var.bind_auto_snapshot_policy)} / ${jsonencode(var.backup_delete_disk)}, got: ${jsonencode(output.disk_security_configuration_bind)} / ${jsonencode(output.disk_security_configuration_backup)}"
  }
}

run "update_disk_security_configuration" {
  command = apply

  # Both configuration items are Optional and mutable (no ForceNew): changing
  # them must update in place through ModifyDiskSecurityConfigurations.
  variables {
    bind_auto_snapshot_policy = var.bind_auto_snapshot_policy_updated
    backup_delete_disk        = var.backup_delete_disk_updated
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.id == run.create_disk_security_configuration.disk_security_configuration_id
    error_message = "an attribute update must keep the same resource ${run.create_disk_security_configuration.disk_security_configuration_id}, got: ${tencentcloud_cbs_disk_security_configuration.example.id}"
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy == toset(var.bind_auto_snapshot_policy_updated)
    error_message = "bind_auto_snapshot_policy should be updated in place to ${jsonencode(var.bind_auto_snapshot_policy_updated)}, got: ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy)}"
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk == toset(var.backup_delete_disk_updated)
    error_message = "backup_delete_disk should be updated in place to ${jsonencode(var.backup_delete_disk_updated)}, got: ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk)}"
  }

  assert {
    condition     = output.disk_security_configuration_bind == toset(var.bind_auto_snapshot_policy_updated) && output.disk_security_configuration_backup == toset(var.backup_delete_disk_updated)
    error_message = "outputs should reflect the updated sets after the in-place update, got: ${jsonencode(output.disk_security_configuration_bind)} / ${jsonencode(output.disk_security_configuration_backup)}"
  }
}

run "converged_plan_disk_security_configuration" {
  command = plan

  # Re-plan with the same updated inputs: the configuration is converged, the
  # refresh (DescribeDiskSecurityConfigurations) must succeed and keep the id.
  variables {
    bind_auto_snapshot_policy = var.bind_auto_snapshot_policy_updated
    backup_delete_disk        = var.backup_delete_disk_updated
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.id == run.update_disk_security_configuration.disk_security_configuration_id
    error_message = "the converged plan should keep the resource id ${run.update_disk_security_configuration.disk_security_configuration_id}, got: ${tencentcloud_cbs_disk_security_configuration.example.id}"
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy == toset(var.bind_auto_snapshot_policy_updated) && tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk == toset(var.backup_delete_disk_updated)
    error_message = "the converged plan should keep the updated zones ${jsonencode(var.bind_auto_snapshot_policy_updated)} / ${jsonencode(var.backup_delete_disk_updated)}, got: ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.bind_auto_snapshot_policy)} / ${jsonencode(tencentcloud_cbs_disk_security_configuration.example.backup_delete_disk)}"
  }
}
