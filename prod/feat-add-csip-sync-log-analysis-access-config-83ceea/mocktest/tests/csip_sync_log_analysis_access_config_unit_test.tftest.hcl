# Mock tests for tencentcloud_csip_sync_log_analysis_access_config
# (config form-B resource: SyncLogAnalysisAccessConfig write for both Create
# and Update, DescribeLogAnalysisAccessSyncList read, csip v20221121).
#
# Schema authority: the resource exposes the Required arguments sync_mode (int)
# and target_app_ids (list of int), the Optional argument member_id (list of
# string) and the Computed opaque identity attribute id (string, minted by the
# provider — the write API carries no locator).
#
# Coverage:
#  1. plan with the full config -> schema accepts every Optional argument;
#  2. plan with the minimal config (only Required arguments) -> Optional
#     arguments may be omitted;
#  3. apply with override_resource -> configuration accepted, provider-minted
#     identity resolves, outputs/references resolve;
#  4. Required-argument negatives (neg_missing_required_sync_mode /
#     neg_missing_required_target_app_ids) are verified from the command line
#     (negatives/ + run_negatives.sh) because "Missing required argument" is a
#     Terraform core config error that expect_failures cannot capture.

override_resource {
  target = tencentcloud_csip_sync_log_analysis_access_config.full
  values = {
    id = "csip-sync-config-full-opaque-token"
  }
}

override_resource {
  target = tencentcloud_csip_sync_log_analysis_access_config.minimal
  values = {
    id = "csip-sync-config-minimal-opaque-token"
  }
}

# Full config schema plan: sync_mode / target_app_ids / member_id are validated
# against the provider schema.
run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.full.sync_mode == 2 && length(tencentcloud_csip_sync_log_analysis_access_config.full.target_app_ids) == 2 && contains(tencentcloud_csip_sync_log_analysis_access_config.full.target_app_ids, 1300000002)
    error_message = "Required arguments sync_mode / target_app_ids should keep configured values during plan"
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.full.member_id != null && length(tencentcloud_csip_sync_log_analysis_access_config.full.member_id) == 2 && contains(tencentcloud_csip_sync_log_analysis_access_config.full.member_id, "mem-12345")
    error_message = "Optional member_id should be accepted by the schema as a list of strings"
  }
}

# Minimal config schema plan: Optional member_id omitted must pass.
run "minimal_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.minimal.sync_mode == 1 && length(tencentcloud_csip_sync_log_analysis_access_config.minimal.target_app_ids) == 1 && tencentcloud_csip_sync_log_analysis_access_config.minimal.target_app_ids[0] == 1300000001
    error_message = "minimal Required-only config should plan successfully with configured values"
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.minimal.member_id == null
    error_message = "Optional member_id omitted should remain null in plan"
  }
}

# Apply with override_resource: configuration accepted by the provider, mocked
# identity attribute resolvable and outputs referenceable.
run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.full.id == "csip-sync-config-full-opaque-token" && output.full_config_id == "csip-sync-config-full-opaque-token"
    error_message = "resource id should resolve to the mocked identity and through the output"
  }

  assert {
    condition     = output.full_config_sync_mode == 2 && length(tencentcloud_csip_sync_log_analysis_access_config.full.target_app_ids) == 2 && contains(tencentcloud_csip_sync_log_analysis_access_config.full.member_id, "mem-67890")
    error_message = "configured sync_mode / target_app_ids / member_id should survive into state"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.minimal.id == "csip-sync-config-minimal-opaque-token" && output.minimal_config_id == "csip-sync-config-minimal-opaque-token"
    error_message = "minimal resource identity should resolve through state and output"
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.minimal.sync_mode == 1 && tencentcloud_csip_sync_log_analysis_access_config.minimal.member_id == null
    error_message = "minimal configured sync_mode should be persisted and omitted member_id stay null"
  }
}
