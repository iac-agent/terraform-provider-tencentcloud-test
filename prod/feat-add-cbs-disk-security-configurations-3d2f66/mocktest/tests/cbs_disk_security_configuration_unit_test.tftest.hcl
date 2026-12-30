# Mock tests for tencentcloud_cbs_disk_security_configuration
# (DescribeDiskSecurityConfigurations read + ModifyDiskSecurityConfigurations
# write + DeleteDiskSecurityConfigurations delete, cbs v20170312, config
# subtype form B: account-level global singleton, state id mints
# fwHelper.BuildToken()).
#
# Schema authority: the resource exposes only
#  - id (Computed string)
#  - bind_auto_snapshot_policy (Optional+Computed set of string)
#  - backup_delete_disk (Optional+Computed set of string)
# There are NO Required arguments, so no neg_missing_required_* cases exist.
#
# Coverage:
#  1. plan with both Optional arguments configured -> schema accepts the sets;
#  2. plan with the empty/minimal config -> Optional arguments may be omitted;
#  3. apply with override_resource -> configuration accepted, id resolves,
#     outputs/references resolve.
#
# All mocked values are self-invented placeholders.

override_resource {
  target = tencentcloud_cbs_disk_security_configuration.full
  values = {
    id                        = "cbs-dsc-mock-full-0001"
    bind_auto_snapshot_policy = ["ap-guangzhou-3", "ap-guangzhou-4"]
    backup_delete_disk        = ["ap-shanghai-2"]
  }
}

override_resource {
  target = tencentcloud_cbs_disk_security_configuration.minimal
  values = {
    id                        = "cbs-dsc-mock-minimal-0001"
    bind_auto_snapshot_policy = ["ap-guangzhou-3"]
    backup_delete_disk        = ["ap-shanghai-2"]
  }
}

# Full config schema plan: both Optional+Computed set attributes validated.
run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.full.bind_auto_snapshot_policy == toset(["ap-guangzhou-3", "ap-guangzhou-4"])
    error_message = "bind_auto_snapshot_policy should be accepted as a set of strings and keep the configured values at plan time"
  }

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.full.backup_delete_disk == toset(["ap-shanghai-2"])
    error_message = "backup_delete_disk should be accepted as a set of strings and keep the configured values at plan time"
  }
}

# Minimal config schema plan: Optional+Computed arguments omitted must pass
# schema validation (values are unknown at plan time, so no value assert here).
run "minimal_config_plan" {
  command = plan
}

# Apply with override_resource: configuration accepted, id resolves and
# outputs referencing the resource resolve.
run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.full.id == "cbs-dsc-mock-full-0001"
    error_message = "resource id should resolve to the mocked value"
  }

  assert {
    condition     = output.full_id == "cbs-dsc-mock-full-0001"
    error_message = "output referencing the resource id should resolve"
  }

  assert {
    condition     = output.full_bind_auto_snapshot_policy == toset(["ap-guangzhou-3", "ap-guangzhou-4"]) && output.full_backup_delete_disk == toset(["ap-shanghai-2"])
    error_message = "outputs referencing the configured set attributes should resolve"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_cbs_disk_security_configuration.minimal.id == "cbs-dsc-mock-minimal-0001" && output.minimal_id == "cbs-dsc-mock-minimal-0001"
    error_message = "minimal resource identity should resolve through state and output"
  }
}
