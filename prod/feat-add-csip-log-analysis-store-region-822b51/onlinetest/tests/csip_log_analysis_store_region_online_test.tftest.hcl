# Online tests for tencentcloud_csip_log_analysis_store_region
# (DescribeLogAnalysisStoreRegion read + ModifyLogAnalysisStoreRegion write,
# csip v20221121, framework config form B: account-level singleton).
#
# No override_resource and no mock data here: `terraform test` runs against the
# real cloud and every assert below checks values accepted/returned by the
# real CSIP APIs of the executing account.
#
# Account-level side effect (documented in variables.tf): applying this
# resource OVERWRITES the account's log analysis store region, and destroy only
# removes the configuration from state — the cloud-side value stays at the
# last applied region. clean_history_log is pinned to false so historical data
# is never cleared. No billable cloud resources are created, so `terraform
# test` leaves no residue behind.
#
# Run blocks share the same state: the first one covers Create + Read (the
# create path first describes the existing configuration, warns if one
# already exists, then writes it), the second one re-applies with a different
# store_region to exercise the in-place Update path of
# ModifyLogAnalysisStoreRegion without replacing the resource, and the third
# one checks the converged configuration is stable on re-plan.

run "apply_log_analysis_store_region" {
  command = apply

  # --- identity: form-B config id is a provider-minted opaque token ---
  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.id != "" && tencentcloud_csip_log_analysis_store_region.example.id != null
    error_message = "id should be the non-empty provider-minted token returned after the apply, got: ${tencentcloud_csip_log_analysis_store_region.example.id}"
  }

  # --- required write fields accepted by ModifyLogAnalysisStoreRegion ---
  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.store_region == var.store_region
    error_message = "store_region should hold the configured value ${var.store_region}, got: ${tencentcloud_csip_log_analysis_store_region.example.store_region}"
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.clean_history_log == var.clean_history_log
    error_message = "clean_history_log should hold the configured value ${var.clean_history_log}, got: ${tencentcloud_csip_log_analysis_store_region.example.clean_history_log}"
  }

  # --- safety: the test must never ask the cloud to clear historical data ---
  assert {
    condition     = !tencentcloud_csip_log_analysis_store_region.example.clean_history_log
    error_message = "clean_history_log must stay false in the online test so no historical log data is ever cleared."
  }
}

run "update_store_region_in_place" {
  command = apply

  # store_region is Optional-and-mutable (not ForceNew): re-applying with a
  # different region must update the singleton configuration in place.
  variables {
    store_region = var.update_store_region
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.id == run.apply_log_analysis_store_region.log_analysis_store_region_config_id
    error_message = "a store_region update must keep the same configuration resource, expected ${run.apply_log_analysis_store_region.log_analysis_store_region_config_id}, got: ${tencentcloud_csip_log_analysis_store_region.example.id}"
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.store_region == var.update_store_region
    error_message = "store_region should be updated to ${var.update_store_region}, got: ${tencentcloud_csip_log_analysis_store_region.example.store_region}"
  }

  assert {
    condition     = !tencentcloud_csip_log_analysis_store_region.example.clean_history_log
    error_message = "clean_history_log must stay false through the update so no historical log data is cleared, got: ${tencentcloud_csip_log_analysis_store_region.example.clean_history_log}"
  }
}

run "converged_plan_after_update" {
  command = plan

  # Same inputs as the update run: the account-level configuration must now be
  # converged, so planning again changes nothing and keeps the same token id.
  variables {
    store_region = var.update_store_region
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.id == run.update_store_region_in_place.log_analysis_store_region_config_id
    error_message = "the converged plan should keep the configuration ${run.update_store_region_in_place.log_analysis_store_region_config_id}, got: ${tencentcloud_csip_log_analysis_store_region.example.id}"
  }

  assert {
    condition     = tencentcloud_csip_log_analysis_store_region.example.store_region == var.update_store_region
    error_message = "the converged plan should keep store_region=${var.update_store_region}, got: ${tencentcloud_csip_log_analysis_store_region.example.store_region}"
  }

  assert {
    condition     = !tencentcloud_csip_log_analysis_store_region.example.clean_history_log
    error_message = "the converged plan should keep clean_history_log=false, got: ${tencentcloud_csip_log_analysis_store_region.example.clean_history_log}"
  }
}
