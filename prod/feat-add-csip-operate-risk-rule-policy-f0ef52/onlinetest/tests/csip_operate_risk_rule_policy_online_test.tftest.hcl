# Online test for the tencentcloud_csip_operate_risk_rule_policy action
# (OperateRiskRulePolicy, CSIP 2022-11-21). No mock override is used: the
# actions are invoked against the REAL cloud of the executing account.
#
# An action has no state and no referenceable attributes, so the real-cloud
# verification is the apply itself: each OperateRiskRulePolicy call must
# return success, otherwise the action_trigger's on_failure = halt fails the
# run. The asserts verify that both trigger resources were created (i.e. both
# enable and disable invocations really fired) and that the trigger wiring
# echoes the intended operation.
#
# Cloud-side effect (documented in variables.tf): the rules in var.rule_ids are
# enabled and then disabled, ending DISABLED. No cloud resource is created or
# deleted, so `terraform test` leaves no residue behind.

run "enable_custom_risk_rules" {
  command = apply

  # The enable trigger resource was created, so the enable invocation of the
  # action fired against the real cloud.
  assert {
    condition     = terraform_data.enable_rules.id != null && terraform_data.enable_rules.id != ""
    error_message = "enable trigger resource should have been created so the enable action fired"
  }

  assert {
    condition     = terraform_data.enable_rules.input == "enable csip custom risk rules"
    error_message = "enable trigger resource input should match the enable operation configuration"
  }

  assert {
    condition     = terraform_data.enable_rules.output == "enable csip custom risk rules"
    error_message = "enable trigger resource output should echo the enable operation input"
  }
}

run "disable_custom_risk_rules" {
  command = apply

  # The disable trigger resource was created (after the enable one, pinned by
  # depends_on), so the disable invocation of the action fired afterwards.
  assert {
    condition     = terraform_data.disable_rules.id != null && terraform_data.disable_rules.id != ""
    error_message = "disable trigger resource should have been created so the disable action fired"
  }

  assert {
    condition     = terraform_data.disable_rules.input == "disable csip custom risk rules"
    error_message = "disable trigger resource input should match the disable operation configuration"
  }

  assert {
    condition     = terraform_data.disable_rules.output == "disable csip custom risk rules"
    error_message = "disable trigger resource output should echo the disable operation input"
  }

  # Re-applying does not re-invoke the actions: the trigger resources already
  # exist, so the second run is a no-op apply.
  assert {
    condition     = terraform_data.enable_rules.output == "enable csip custom risk rules"
    error_message = "enable trigger resource should stay untouched by the second apply"
  }
}
