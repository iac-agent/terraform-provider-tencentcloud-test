# Mocked cloud state for tencentcloud_waf_custom_rule (AddCustomRule / ModifyCustomRule).
# Values are self-invented mocks; asserts verify only that the configuration is accepted,
# computed attributes resolve, and configured values survive plan/apply consistently.

override_resource {
  target = tencentcloud_waf_custom_rule.full
  values = {
    id          = "example.mock.com:6100001"
    rule_id     = "6100001"
    name        = "tf-mock-full-rule"
    sort_id     = "5"
    expire_time = "1893427200"
    domain      = "example.mock.com"
    action_type = "1"
    redirect    = "https://example.mock.com/blocked"
    status      = "1"
    job_type    = "TimedJob"
  }
}

override_resource {
  target = tencentcloud_waf_custom_rule.minimal
  values = {
    id          = "example.mock.com:6100002"
    rule_id     = "6100002"
    name        = "tf-mock-minimal-rule"
    sort_id     = "10"
    expire_time = "0"
    domain      = "example.mock.com"
    action_type = "3"
    status      = "1"
  }
}

override_resource {
  target = tencentcloud_waf_custom_rule.closed
  values = {
    id          = "example.mock.com:6100003"
    rule_id     = "6100003"
    name        = "tf-mock-closed-rule"
    sort_id     = "20"
    expire_time = "1893427200"
    domain      = "example.mock.com"
    action_type = "1"
    status      = "0"
    job_type    = "TimedJob"
  }
}

# Full: computed rule_id resolves, id composed of domain + rule_id, configured values kept
run "full_rule_create_and_readback" {
  command = apply

  assert {
    condition     = tencentcloud_waf_custom_rule.full.id == "example.mock.com:6100001"
    error_message = "resource id should be the mocked domain:rule_id composite"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.full.rule_id == "6100001"
    error_message = "computed rule_id should resolve to the mocked value"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.full.domain == local.mock_domain
    error_message = "domain should keep the configured value"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.full.name == "tf-mock-full-rule" && tencentcloud_waf_custom_rule.full.sort_id == "5" && tencentcloud_waf_custom_rule.full.expire_time == "1893427200"
    error_message = "name / sort_id / expire_time should keep the configured values"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.full.action_type == "1" && tencentcloud_waf_custom_rule.full.redirect == "https://example.mock.com/blocked" && tencentcloud_waf_custom_rule.full.status == "1"
    error_message = "action_type / redirect / status should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_waf_custom_rule.full.strategies) == 2
    error_message = "strategies list should keep both configured entries"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.full.strategies[0].field == "IP" && tencentcloud_waf_custom_rule.full.strategies[0].compare_func == "ipmatch"
    error_message = "first strategy should keep field and compare_func"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.full.strategies[1].field == "URL" && tencentcloud_waf_custom_rule.full.strategies[1].case_not_sensitive == 1
    error_message = "second strategy should keep field and case_not_sensitive"
  }
}

# Minimal: only required fields, optional/computed fields omitted, plan still passes
run "minimal_rule_required_only" {
  command = apply

  assert {
    condition     = tencentcloud_waf_custom_rule.minimal.id == "example.mock.com:6100002"
    error_message = "minimal rule id should be the mocked composite id"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.minimal.name == "tf-mock-minimal-rule" && tencentcloud_waf_custom_rule.minimal.expire_time == "0"
    error_message = "minimal rule should keep name and never-expire expire_time"
  }

  assert {
    condition     = tencentcloud_waf_custom_rule.minimal.status == null || tencentcloud_waf_custom_rule.minimal.status == "1"
    error_message = "status is optional and may be omitted under override; if set it must be the default open (1)"
  }
}

# Closed rule: status = "0" configuration is accepted by the schema
run "closed_rule_status_zero" {
  command = apply

  assert {
    condition     = tencentcloud_waf_custom_rule.closed.status == "0"
    error_message = "closed rule status should be the mocked 0"
  }

  assert {
    condition     = output.closed_rule_id == tencentcloud_waf_custom_rule.closed.rule_id
    error_message = "output should reference the closed rule's computed rule_id"
  }
}

# Plan-only: optional+computed job_type / job_date_time may be omitted in plan
run "plan_job_datetime_optional_computed" {
  command = plan

  assert {
    condition     = tencentcloud_waf_custom_rule.minimal.action_type == "3"
    error_message = "plan should keep the configured action_type"
  }
}
