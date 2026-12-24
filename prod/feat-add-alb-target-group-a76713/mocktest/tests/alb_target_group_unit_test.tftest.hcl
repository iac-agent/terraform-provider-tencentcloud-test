# Mock overrides: the provider's Create/Read are not executed under
# override_resource; the values below only satisfy state so that outputs,
# references and apply-time assertions can be resolved.

override_resource {
  target = tencentcloud_alb_target_group.minimal
  values = {
    id = "lbtg-12345678"
  }
}

override_resource {
  target = tencentcloud_alb_target_group.full
  values = {
    id = "lbtg-87654321"
  }
}

# Schema layer: a configuration carrying only the required arguments (plus the
# minimal valid health_check_config form the provider validator demands) must
# plan cleanly; every other optional attribute is Optional+Computed.
run "plan_minimal_required_only" {
  command = plan
}

# Schema layer: a configuration exercising every optional attribute (protocol,
# target_group_name, scheduler_algorithm, keepalive_enabled, nested
# health_check_config / sticky_session_config, tags and timeouts) must plan
# cleanly.
run "plan_full_configuration" {
  command = plan
}

# Apply + override: configuration is accepted and the id/output resolve.
run "apply_minimal_target_group" {
  command = apply

  assert {
    condition     = tencentcloud_alb_target_group.minimal.id == "lbtg-12345678"
    error_message = "minimal target group state id should resolve to the mocked id"
  }

  assert {
    condition     = output.target_group_id == "lbtg-12345678"
    error_message = "target group id output should resolve"
  }
}

run "apply_full_target_group" {
  command = apply

  assert {
    condition     = tencentcloud_alb_target_group.full.id == "lbtg-87654321"
    error_message = "full target group state id should resolve to the mocked id"
  }

  assert {
    condition     = output.target_group_health_host == "health.example.com"
    error_message = "nested health check host reference should resolve"
  }

  assert {
    condition     = tencentcloud_alb_target_group.full.sticky_session_config.cookie == "tf-mock-cookie" && tencentcloud_alb_target_group.full.sticky_session_config.cookie_timeout == 2000
    error_message = "sticky session config should keep the configured values"
  }
}
