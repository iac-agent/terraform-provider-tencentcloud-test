# Online tests for tencentcloud_csip_sync_log_analysis_access_config
# (config form-B resource: SyncLogAnalysisAccessConfig write for both Create
# and Update, DescribeLogAnalysisAccessSyncList read, csip v20221121).
#
# No override_resource / mock values are used: every run block applies against
# the real cloud and asserts the values read back through
# DescribeLogAnalysisAccessSyncList. Destroy is a no-op on the cloud side (the
# configuration is account-level and the provider only removes it from state),
# so nothing is left behind in the account after `terraform test`.
#
# Coverage:
#  1. apply_create_config: Create + Read — the provider-minted opaque id is
#     non-empty, the configured sync_mode / target_app_ids are kept in state,
#     the Optional member_id stays null when omitted, and the outputs mirror
#     the resource state.
#  2. update_sync_mode: Update path — sync_mode is Optional-less (Required,
#     mutable, no replace modifier in the schema), so overriding sync_mode
#     updates the configuration in place (same id, no recreation) via
#     SyncLogAnalysisAccessConfig and the new value must be read back.

run "apply_create_config" {
  command = apply

  # --- identity minted by the provider (write API has no locator) ---
  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.example.id != null && tencentcloud_csip_sync_log_analysis_access_config.example.id != ""
    error_message = "id should be a non-empty provider-minted opaque token, got: ${tencentcloud_csip_sync_log_analysis_access_config.example.id}"
  }

  assert {
    condition     = output.config_id == tencentcloud_csip_sync_log_analysis_access_config.example.id
    error_message = "config_id output should equal the resource id, got output=${output.config_id} id=${tencentcloud_csip_sync_log_analysis_access_config.example.id}"
  }

  # --- configured arguments survive into state ---
  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.example.sync_mode == var.sync_mode
    error_message = "sync_mode should be read back as ${var.sync_mode}, got: ${tencentcloud_csip_sync_log_analysis_access_config.example.sync_mode}"
  }

  assert {
    condition     = length(tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids) == length(local.target_app_ids) && tolist(tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids) == tolist(local.target_app_ids)
    error_message = "target_app_ids should be read back as ${jsonencode(local.target_app_ids)}, got: ${jsonencode(tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids)}"
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.example.member_id == null
    error_message = "Optional member_id omitted should stay null in state, got: ${jsonencode(tencentcloud_csip_sync_log_analysis_access_config.example.member_id)}"
  }

  # --- the target AppIDs derive from the executing account credentials ---
  assert {
    condition     = length(local.target_app_ids) >= 1 && local.target_app_ids[0] > 0
    error_message = "target_app_ids should resolve to at least one positive AppID, got: ${jsonencode(local.target_app_ids)}"
  }

  assert {
    condition     = can(regex("^[0-9]+$", output.account_app_id)) && tonumber(output.account_app_id) > 0
    error_message = "account_app_id should be the numeric AppID of the executing credentials, got: ${output.account_app_id}"
  }
}

run "update_sync_mode" {
  command = apply

  # sync_mode is mutable (no replace modifier), so this must be an in-place
  # SyncLogAnalysisAccessConfig update keeping the same provider-minted id.
  variables {
    sync_mode = 1
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.example.id == run.apply_create_config.config_id
    error_message = "Updating sync_mode should be in-place and keep the same id, old=${run.apply_create_config.config_id} new=${tencentcloud_csip_sync_log_analysis_access_config.example.id}"
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.example.id != null && tencentcloud_csip_sync_log_analysis_access_config.example.id != ""
    error_message = "id should stay non-empty after update, got: ${tencentcloud_csip_sync_log_analysis_access_config.example.id}"
  }

  assert {
    condition     = tencentcloud_csip_sync_log_analysis_access_config.example.sync_mode == 1
    error_message = "sync_mode should be read back as the new value 1 after update, got: ${tencentcloud_csip_sync_log_analysis_access_config.example.sync_mode}"
  }

  assert {
    condition     = length(tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids) == length(local.target_app_ids) && tolist(tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids) == tolist(local.target_app_ids)
    error_message = "target_app_ids should be preserved by the in-place update, got: ${jsonencode(tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids)}"
  }

  assert {
    condition     = output.config_sync_mode == 1 && output.config_id == tencentcloud_csip_sync_log_analysis_access_config.example.id
    error_message = "outputs should reflect the updated sync_mode and the unchanged id, got sync_mode=${output.config_sync_mode} id=${output.config_id}"
  }
}
