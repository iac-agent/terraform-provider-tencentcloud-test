# Online tests for the tencentcloud_organization_policies data source
# (ListPolicies, organization v20210331).
#
# No override_data / mock values are used: every run block applies the data
# blocks against the REAL cloud API and asserts the actual ListPolicies response.
# The API is a pure read with no side effects, so nothing is created and nothing
# has to be destroyed afterwards (fully idempotent / destroyable).

run "query_all_policies" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition     = data.tencentcloud_organization_policies.all.id != null && data.tencentcloud_organization_policies.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_organization_policies.all.id}"
  }

  # --- omitted inputs stay null in state ---
  assert {
    condition     = data.tencentcloud_organization_policies.all.keyword == null && data.tencentcloud_organization_policies.all.policy_type == null && data.tencentcloud_organization_policies.all.scope == null
    error_message = "keyword / policy_type / scope should stay null when omitted from the configuration"
  }

  # --- list is always a list (possibly empty, never null) ---
  assert {
    condition     = data.tencentcloud_organization_policies.all.list != null
    error_message = "list should be a list (possibly empty), not null"
  }

  # --- every returned policy carries a usable identity and well-formed fields ---
  assert {
    condition = alltrue([
      for p in data.tencentcloud_organization_policies.all.list :
      p.policy_id != null && p.policy_name != null && p.policy_name != ""
    ])
    error_message = "every returned policy should carry a non-null policy_id and a non-empty policy_name, got: ${jsonencode([for p in data.tencentcloud_organization_policies.all.list : { id = p.policy_id, name = p.policy_name }])}"
  }

  assert {
    condition = alltrue([
      for p in data.tencentcloud_organization_policies.all.list :
      p.type == 1 || p.type == 2
    ])
    error_message = "every returned policy should have type 1 (custom) or 2 (preset), got: ${jsonencode([for p in data.tencentcloud_organization_policies.all.list : p.type])}"
  }

  assert {
    condition = alltrue([
      for p in data.tencentcloud_organization_policies.all.list :
      p.attached_times != null && p.attached_times >= 0
    ])
    error_message = "every returned policy should carry a non-negative attached_times, got: ${jsonencode([for p in data.tencentcloud_organization_policies.all.list : p.attached_times])}"
  }

  # --- returned policy ids are distinct ---
  assert {
    condition = (
      length(data.tencentcloud_organization_policies.all.list) ==
      length(distinct([for p in data.tencentcloud_organization_policies.all.list : p.policy_id]))
    )
    error_message = "ListPolicies must not return duplicate policy ids, got: ${jsonencode([for p in data.tencentcloud_organization_policies.all.list : p.policy_id])}"
  }

  # --- repeatability: a second read returns the same policy id set ---
  assert {
    condition     = data.tencentcloud_organization_policies.all_again.id != null && data.tencentcloud_organization_policies.all_again.id != ""
    error_message = "the repeated data source read should also produce a non-empty random token id"
  }

  assert {
    condition = (
      toset([for p in data.tencentcloud_organization_policies.all.list : p.policy_id]) ==
      toset([for p in data.tencentcloud_organization_policies.all_again.list : p.policy_id])
    )
    error_message = "two consecutive unfiltered ListPolicies reads should return the same set of policy ids, got ${jsonencode([for p in data.tencentcloud_organization_policies.all.list : p.policy_id])} vs ${jsonencode([for p in data.tencentcloud_organization_policies.all_again.list : p.policy_id])}"
  }
}

run "query_preset_policies" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_policies.preset.id != null && data.tencentcloud_organization_policies.preset.id != ""
    error_message = "the preset-scope data source id should be a non-empty random token, got: ${data.tencentcloud_organization_policies.preset.id}"
  }

  # --- the configured input is echoed back into state unchanged ---
  assert {
    condition     = data.tencentcloud_organization_policies.preset.scope == var.scope_preset
    error_message = "scope should keep the configured value ${var.scope_preset}, got: ${data.tencentcloud_organization_policies.preset.scope}"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.preset.keyword == null && data.tencentcloud_organization_policies.preset.policy_type == null
    error_message = "keyword / policy_type should stay null when only scope is configured"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.preset.list != null
    error_message = "list should be a list (possibly empty), not null"
  }

  # --- scope=QCS only returns preset policies (type == 2) ---
  assert {
    condition = alltrue([
      for p in data.tencentcloud_organization_policies.preset.list :
      p.type == 2 && p.policy_id != null && p.policy_name != null && p.policy_name != ""
    ])
    error_message = "every policy returned with scope=QCS should be a preset policy (type 2) with non-empty id/name, got: ${jsonencode([for p in data.tencentcloud_organization_policies.preset.list : { id = p.policy_id, name = p.policy_name, type = p.type }])}"
  }
}

run "query_custom_policies" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_policies.custom.id != null && data.tencentcloud_organization_policies.custom.id != ""
    error_message = "the custom-scope data source id should be a non-empty random token, got: ${data.tencentcloud_organization_policies.custom.id}"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.custom.scope == var.scope_custom
    error_message = "scope should keep the configured value ${var.scope_custom}, got: ${data.tencentcloud_organization_policies.custom.scope}"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.custom.list != null
    error_message = "list should be a list (possibly empty), not null"
  }

  # --- scope=Local only returns custom policies (type == 1) ---
  assert {
    condition = alltrue([
      for p in data.tencentcloud_organization_policies.custom.list :
      p.type == 1 && p.policy_id != null && p.policy_name != null && p.policy_name != ""
    ])
    error_message = "every policy returned with scope=Local should be a custom policy (type 1) with non-empty id/name, got: ${jsonencode([for p in data.tencentcloud_organization_policies.custom.list : { id = p.policy_id, name = p.policy_name, type = p.type }])}"
  }
}

run "query_tag_policies" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_policies.tag_policy.id != null && data.tencentcloud_organization_policies.tag_policy.id != ""
    error_message = "the tag-policy data source id should be a non-empty random token, got: ${data.tencentcloud_organization_policies.tag_policy.id}"
  }

  # --- the configured inputs are echoed back into state unchanged ---
  assert {
    condition     = data.tencentcloud_organization_policies.tag_policy.policy_type == var.policy_type_tag && data.tencentcloud_organization_policies.tag_policy.scope == var.scope_all
    error_message = "policy_type / scope should keep the configured values ${var.policy_type_tag} / ${var.scope_all}, got: ${data.tencentcloud_organization_policies.tag_policy.policy_type} / ${data.tencentcloud_organization_policies.tag_policy.scope}"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.tag_policy.list != null
    error_message = "list should be a list (possibly empty), not null"
  }

  assert {
    condition = alltrue([
      for p in data.tencentcloud_organization_policies.tag_policy.list :
      p.policy_id != null && p.policy_name != null && p.policy_name != "" && (p.type == 1 || p.type == 2)
    ])
    error_message = "every returned tag policy should carry a non-null id, non-empty name and type 1 or 2, got: ${jsonencode([for p in data.tencentcloud_organization_policies.tag_policy.list : { id = p.policy_id, name = p.policy_name, type = p.type }])}"
  }
}

run "query_keyword_no_match" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_policies.keyword_no_match.id != null && data.tencentcloud_organization_policies.keyword_no_match.id != ""
    error_message = "the keyword-filtered data source id should be a non-empty random token, got: ${data.tencentcloud_organization_policies.keyword_no_match.id}"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.keyword_no_match.keyword == var.keyword_no_match && data.tencentcloud_organization_policies.keyword_no_match.scope == var.scope_all
    error_message = "keyword / scope should keep the configured values ${var.keyword_no_match} / ${var.scope_all}, got: ${data.tencentcloud_organization_policies.keyword_no_match.keyword} / ${data.tencentcloud_organization_policies.keyword_no_match.scope}"
  }

  assert {
    condition     = data.tencentcloud_organization_policies.keyword_no_match.list != null
    error_message = "list should be a list (possibly empty), not null"
  }

  # --- a placeholder keyword matches no policy: empty list, never an error ---
  assert {
    condition     = length(data.tencentcloud_organization_policies.keyword_no_match.list) == 0
    error_message = "keyword=${var.keyword_no_match} should match no policy, got: ${jsonencode([for p in data.tencentcloud_organization_policies.keyword_no_match.list : p.policy_name])}"
  }
}
