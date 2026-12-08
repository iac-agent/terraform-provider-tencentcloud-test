# tencentcloud_csip_cfg_risk_pdf_report_export_job is a Framework action: a
# one-time CreateCFGRiskPDFReportExportJob invocation. It holds no state and
# exposes no referenceable attributes, so mock tests cover:
#  1. mock_provider "tencentcloud": invoking the action never calls the real
#     CSIP API;
#  2. the action config block (standard_id + all optional attributes:
#     member_id / filters{name,values,exact_match} / limit / offset / order /
#     by / asset_tag_ids / timeouts.invoke) is validated by Terraform against
#     the provider's real action schema during plan - wrong attribute names or
#     types fail the run;
#  3. optional attributes omitted -> plan still succeeds;
#  4. the triggering terraform_data resource is created, i.e. the
#     lifecycle.action_trigger wiring works end to end.

mock_provider "tencentcloud" {
  alias = "mock"
}

# Minimal config: only the Required standard_id is set, all Optional
# attributes omitted. Plan validates the config against the provider schema.
run "minimal_config_plan" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }
}

# Full config: every Optional attribute set (filters nested object, member_id
# string set, asset_tag_ids int set, pagination, sorting, timeouts.invoke).
run "full_config_plan" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }

  variables {
    member_id = ["mem-6wfo0fzks3"]
    filters = [
      {
        name        = "Status"
        values      = ["CHECKING"]
        exact_match = "1"
      },
    ]
    limit         = 10
    offset        = 0
    order         = "DESC"
    by            = "RiskCount"
    asset_tag_ids = [110001]
    invoke_timeout = "20m"
  }
}

# Apply: the terraform_data trigger is created, which fires the action invoke
# through the mock provider (no real cloud call).
run "invoke_action_apply" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.export_trigger.output == "create csip cfg risk pdf report export job"
    error_message = "trigger resource output should echo the export job input"
  }

  assert {
    condition     = terraform_data.export_trigger.id != null && terraform_data.export_trigger.id != ""
    error_message = "trigger resource should have been created so the action trigger fired"
  }
}

# Second apply: no changes, the one-time action trigger does not re-fire.
run "reapply_is_stable" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.export_trigger.id != null && terraform_data.export_trigger.id != ""
    error_message = "trigger resource should still exist after re-apply"
  }
}
