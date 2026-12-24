# Mock overrides: the provider's Create/Read are not executed under
# override_resource; the values below only satisfy state so that outputs,
# references and apply-time assertions can be resolved.

override_resource {
  target = tencentcloud_alb_rule.minimal
  values = {
    id = "rule-11111111"
  }
}

override_resource {
  target = tencentcloud_alb_rule.full
  values = {
    id = "rule-22222222"
  }
}

# Schema layer: a configuration carrying only the required arguments must
# plan cleanly (optional attributes are Optional+Computed and default).
run "plan_minimal_required_only" {
  command = plan
}

# Schema layer: a configuration exercising every optional attribute must
# plan cleanly.
run "plan_full_configuration" {
  command = plan
}

# Apply + override: configuration is accepted and references resolve.
run "apply_minimal_rule" {
  command = apply

  assert {
    condition     = tencentcloud_alb_rule.minimal.id == "rule-11111111"
    error_message = "rule state id should resolve to the mocked id"
  }

  assert {
    condition     = output.rule_forward_target == "lbtg-12345678"
    error_message = "nested action target group reference should resolve"
  }
}

run "apply_full_rule" {
  command = apply

  assert {
    condition     = tencentcloud_alb_rule.full.id == "rule-22222222"
    error_message = "full rule state id should resolve to the mocked id"
  }

  assert {
    condition     = tencentcloud_alb_rule.full.priority == 20 && tencentcloud_alb_rule.full.rule_name == "tf-rule-mocktest"
    error_message = "configured priority and rule_name should keep their values"
  }

  assert {
    condition     = output.full_insert_header_value_type == "SystemDefined"
    error_message = "insert_header_config should keep the configured values"
  }
}
