# Mock overrides: the provider's Create/Read are not executed under
# override_resource; the values below only satisfy state so that outputs,
# references and apply-time assertions can be resolved.

override_resource {
  target = tencentcloud_alb_listener.minimal
  values = {
    id = "alb-12345678#lst-11111111"
  }
}

override_resource {
  target = tencentcloud_alb_listener.full
  values = {
    id = "alb-87654321#lst-22222222"
  }
}

# Schema layer: a configuration carrying only the required arguments must
# plan cleanly (optional attributes are Optional+Computed and default).
run "plan_minimal_required_only" {
  command = plan
}

# Schema layer: a configuration exercising every optional attribute
# (including nested target_group_sticky_session, x_forwarded_for_config and
# tags) must plan cleanly.
run "plan_full_configuration" {
  command = plan
}

# Apply + override: configuration is accepted and references resolve.
run "apply_minimal_listener" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener.minimal.id == "alb-12345678#lst-11111111"
    error_message = "listener state id should resolve to the mocked composite id"
  }

  assert {
    condition     = output.listener_forward_target == "lbtg-12345678"
    error_message = "nested default action target group reference should resolve"
  }
}

run "apply_full_listener" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener.full.id == "alb-87654321#lst-22222222"
    error_message = "full listener state id should resolve to the mocked composite id"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups[0].weight == 20
    error_message = "target group weight should keep the configured value"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_group_sticky_session.enabled == true && tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_group_sticky_session.timeout == 200
    error_message = "target group sticky session should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_mode == "append" && tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_port_enabled == true
    error_message = "x_forwarded_for_config should keep the configured values"
  }
}
