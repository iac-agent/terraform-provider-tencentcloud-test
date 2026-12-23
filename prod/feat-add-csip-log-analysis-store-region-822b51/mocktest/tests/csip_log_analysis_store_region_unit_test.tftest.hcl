# The resource is an account-level singleton config: the id is minted by the
# provider (fwHelper.BuildToken()) and has no cloud-side meaning, so the mock
# id is an opaque self-chosen token. store_region / clean_history_log /
# member_id are write-only fields of ModifyLogAnalysisStoreRegion, so their
# state values are the configured values themselves.

override_resource {
  target = tencentcloud_csip_log_analysis_store_region.full
  values = {
    id = "csip-lasr-mock0001"
  }
}

override_resource {
  target = tencentcloud_csip_log_analysis_store_region.minimal
  values = {
    id = "csip-lasr-mock0002"
  }
}

# Schema-level: full config (all required fields + optional member_id) must
# pass plan.
run "plan_full" {
  command = plan

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.full.store_region == "ap-guangzhou" && tencentcloud_csip_log_analysis_store_region.full.clean_history_log == true
    error_message = "store_region / clean_history_log should keep the configured values in plan"
  }

  assert {
    condition     = length(tencentcloud_csip_log_analysis_store_region.full.member_id) == 2 && contains(tencentcloud_csip_log_analysis_store_region.full.member_id, "member-mock-100001")
    error_message = "member_id set should keep the two configured members in plan"
  }
}

# Schema-level: minimal config (optional member_id omitted) must pass plan.
run "plan_minimal" {
  command = plan

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.minimal.store_region == "ap-shanghai" && tencentcloud_csip_log_analysis_store_region.minimal.clean_history_log == false
    error_message = "minimal config should pass plan with the configured required values"
  }
}

# Apply + override: the config is accepted by the provider, the provider-side
# id is non-empty and the configured values are resolvable in state.
run "apply_full" {
  command = apply

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.full.id != ""
    error_message = "provider-minted id should be non-empty after apply"
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.full.store_region == "ap-guangzhou" && tencentcloud_csip_log_analysis_store_region.full.clean_history_log == true
    error_message = "store_region / clean_history_log should keep the configured values in state"
  }

  assert {
    condition     = contains(tencentcloud_csip_log_analysis_store_region.full.member_id, "member-mock-100002") && length(tencentcloud_csip_log_analysis_store_region.full.member_id) == 2
    error_message = "member_id should keep the two configured members in state"
  }
}

run "apply_minimal" {
  command = apply

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.minimal.id != ""
    error_message = "provider-minted id of the minimal config should be non-empty after apply"
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.minimal.store_region == "ap-shanghai" && tencentcloud_csip_log_analysis_store_region.minimal.clean_history_log == false
    error_message = "minimal config required fields should keep the configured values in state"
  }
}
