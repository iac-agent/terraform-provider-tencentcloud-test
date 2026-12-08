# Online test for the tencentcloud_csip_cfg_risk_pdf_report_export_job action
# (CreateCFGRiskPDFReportExportJob + DescribeExportJobDownloadURL polling,
# CSIP 2022-11-21). No mock override is used: the actions are invoked against
# the REAL cloud of the executing account.
#
# An action has no state and no referenceable attributes, so the real-cloud
# verification is the apply itself: each invoke must (1) succeed on the real
# CreateCFGRiskPDFReportExportJob API and (2) wait for the asynchronous export
# job to reach SUCCESS within the invoke timeout — otherwise the
# action_trigger's on_failure = halt fails the run. The asserts verify that
# both trigger resources were created (i.e. both invocations really fired) and
# that the trigger wiring echoes the intended configuration.
#
# Cloud-side effect (documented in variables.tf): two transient export jobs are
# created for var.standard_id and their generated PDF reports become
# downloadable. No cloud resource is created or destroyed, so `terraform test`
# leaves no residue behind.

run "minimal_config_invoke" {
  command = apply

  # The minimal trigger resource was created, so the minimal invocation of the
  # action (Required standard_id only) fired against the real cloud and the
  # asynchronous export job completed (SUCCESS) within the invoke timeout.
  assert {
    condition     = terraform_data.export_minimal.id != null && terraform_data.export_minimal.id != ""
    error_message = "minimal trigger resource should have been created so the minimal action fired"
  }

  assert {
    condition     = terraform_data.export_minimal.input == "create csip cfg risk pdf report export job (minimal config)"
    error_message = "minimal trigger resource input should match the minimal export job configuration"
  }

  assert {
    condition     = terraform_data.export_minimal.output == "create csip cfg risk pdf report export job (minimal config)"
    error_message = "minimal trigger resource output should echo the minimal export job input"
  }
}

run "full_config_invoke" {
  command = apply

  # The full trigger resource was created (after the minimal one, pinned by
  # depends_on), so the full invocation fired against the real cloud with the
  # nested filter object (filters { name = "Status", values, exact_match }),
  # pagination (limit/offset defaults) and the remaining optional variables
  # (order/by/member_id/asset_tag_ids when provided) — and the asynchronous
  # export job completed (SUCCESS) within the invoke timeout.
  assert {
    condition     = terraform_data.export_full.id != null && terraform_data.export_full.id != ""
    error_message = "full trigger resource should have been created so the full action fired"
  }

  assert {
    condition     = terraform_data.export_full.input == "create csip cfg risk pdf report export job (full config)"
    error_message = "full trigger resource input should match the full export job configuration"
  }

  assert {
    condition     = terraform_data.export_full.output == "create csip cfg risk pdf report export job (full config)"
    error_message = "full trigger resource output should echo the full export job input"
  }

  # Re-applying does not re-invoke the actions: the trigger resources already
  # exist, so the second run block's apply only asserts the full trigger.
  assert {
    condition     = terraform_data.export_minimal.output == "create csip cfg risk pdf report export job (minimal config)"
    error_message = "minimal trigger resource should stay untouched by the second apply"
  }
}
