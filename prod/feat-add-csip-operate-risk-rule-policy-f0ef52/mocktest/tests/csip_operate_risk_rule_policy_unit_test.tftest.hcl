# tencentcloud_csip_operate_risk_rule_policy is a Framework action: a one-time
# enable/disable operation on existing custom risk rules. It holds no state and
# exposes no referenceable attributes ("Actions have no referenceable
# attributes"), so mock tests cover:
#  1. mock_provider "tencentcloud": invoking the action never calls the real
#     CSIP API (verified: the same apply without the mock fails with
#     AuthFailure.SecretIdNotFound, proving the lifecycle.action_trigger really
#     invokes the action during apply);
#  2. the action block configuration (operate_type, rule_ids, check_all,
#     member_id, user_app_id) is validated by Terraform against the provider's
#     real action schema during plan/apply - wrong attribute names or types fail
#     the run;
#  3. the triggering terraform_data resources are created, i.e. the
#     lifecycle.action_trigger wiring works end to end.

mock_provider "tencentcloud" {
  alias = "mock"
}

run "enable_risk_rules" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.enable_rules.input == "enable csip custom risk rules"
    error_message = "trigger resource input should match the enable operation configuration"
  }

  assert {
    condition     = terraform_data.enable_rules.output == "enable csip custom risk rules"
    error_message = "trigger resource output should echo the enable operation input"
  }

  assert {
    condition     = terraform_data.enable_rules.id != null && terraform_data.enable_rules.id != ""
    error_message = "trigger resource should have been created so the action trigger fired"
  }
}

run "disable_all_risk_rules" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.disable_all.input == "disable all csip custom risk rules"
    error_message = "trigger resource input should match the disable-all operation configuration"
  }

  assert {
    condition     = terraform_data.disable_all.output == "disable all csip custom risk rules"
    error_message = "trigger resource output should echo the disable-all operation input"
  }

  assert {
    condition     = terraform_data.disable_all.id != null && terraform_data.disable_all.id != ""
    error_message = "trigger resource should have been created so the action trigger fired"
  }
}
