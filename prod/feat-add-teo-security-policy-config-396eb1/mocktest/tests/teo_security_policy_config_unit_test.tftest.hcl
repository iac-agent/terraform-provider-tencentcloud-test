# Mock tests for tencentcloud_teo_security_policy_config.
# override_resource supplies the state Terraform sees after the mocked
# ModifySecurityPolicy flow. Values are self-consistent fake cloud values;
# assertions focus on the schema accepting the configuration, the planned
# values surviving into the plan, and the mocked id/state mapping.

override_resource {
  target = tencentcloud_teo_security_policy_config.full
  values = {
    id      = "zone-mock0001#ZoneDefaultPolicy"
    zone_id = "zone-mock0001"
    entity  = "ZoneDefaultPolicy"
    host    = null
    template_id = null
  }
}

override_resource {
  target = tencentcloud_teo_security_policy_config.minimal
  values = {
    id      = "zone-mock0002#ZoneDefaultPolicy"
    zone_id = "zone-mock0002"
    entity  = "ZoneDefaultPolicy"
    host    = null
    template_id = null
  }
}

run "plan_full_security_policy" {
  command = plan

  assert {
    condition     = tencentcloud_teo_security_policy_config.full.security_policy[0].custom_rules[0].precise_match_rules[0].name == "tf-mock-precise-rule"
    error_message = "precise_match_rules name should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_teo_security_policy_config.full.security_policy[0].custom_rules[0].precise_match_rules[0].action[0].name == "Redirect" && tencentcloud_teo_security_policy_config.full.security_policy[0].custom_rules[0].precise_match_rules[0].action[0].redirect_action_parameters[0].url == "https://example.com/blocked.html"
    error_message = "action name and redirect_action_parameters.url should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_teo_security_policy_config.full.security_policy[0].rate_limiting_rules[0].rules[0].mode == "Block" && tencentcloud_teo_security_policy_config.full.security_policy[0].rate_limiting_rules[0].rules[0].max_request_threshold == 100
    error_message = "rate_limiting_rules.rules mode and max_request_threshold should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_teo_security_policy_config.full.security_policy[0].rate_limiting_rules[0].rules[0].action[0].name == "Monitor"
    error_message = "rate_limiting_rules.rules action name should be accepted by the schema and planned"
  }
}

run "plan_minimal_config" {
  command = plan

  assert {
    condition     = tencentcloud_teo_security_policy_config.minimal.zone_id == "zone-mock0002" && tencentcloud_teo_security_policy_config.minimal.entity == "ZoneDefaultPolicy"
    error_message = "minimal zone-default policy should plan with only required args"
  }

  assert {
    condition     = length(tencentcloud_teo_security_policy_config.minimal.security_policy) == 0
    error_message = "optional security_policy block should be omitted without error"
  }
}

run "apply_full_with_override" {
  command = apply

  assert {
    condition     = tencentcloud_teo_security_policy_config.full.id == "zone-mock0001#ZoneDefaultPolicy"
    error_message = "id should be the mocked ZoneId#Entity composite id"
  }

  assert {
    condition     = tencentcloud_teo_security_policy_config.full.zone_id == "zone-mock0001" && tencentcloud_teo_security_policy_config.full.entity == "ZoneDefaultPolicy"
    error_message = "zone_id and entity should be persisted in state"
  }
}
