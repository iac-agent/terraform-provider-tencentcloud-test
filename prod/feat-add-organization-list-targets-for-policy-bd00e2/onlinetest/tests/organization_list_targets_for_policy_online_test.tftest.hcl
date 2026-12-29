# Online tests for the tencentcloud_organization_list_targets_for_policy data
# source (ListTargetsForPolicy, organization v20210331).
#
# No override_data / mock values are used: every run block reads against the
# REAL cloud API and asserts the actual ListTargetsForPolicy response.
# The data source is a pure read query; the only managed object is the
# dedicated service control policy created as a dependency (skipped when an
# existing policy_id is supplied), which `terraform test` destroys at the end
# of the run.

run "query_minimal" {
  command = apply

  # --- identity: the state id is a non-empty random token ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.id != null && data.tencentcloud_organization_list_targets_for_policy.minimal.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_organization_list_targets_for_policy.minimal.id}"
  }

  # --- the required policy_id input is retained in state ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.policy_id == output.policy_id
    error_message = "policy_id should be retained in state equal to ${output.policy_id}, got: ${data.tencentcloud_organization_list_targets_for_policy.minimal.policy_id}"
  }

  # --- omitted Optional inputs stay null in state ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.target_type == null && data.tencentcloud_organization_list_targets_for_policy.minimal.policy_type == null && data.tencentcloud_organization_list_targets_for_policy.minimal.keyword == null
    error_message = "target_type / policy_type / keyword should stay null when omitted from the configuration"
  }

  # --- list is always a readable list (possibly empty, never null) ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.list != null && can(length(data.tencentcloud_organization_list_targets_for_policy.minimal.list))
    error_message = "list should be a Computed list (possibly empty), not null"
  }

  # --- every returned target is well formed (related_type 1=node, 2=user) ---
  assert {
    condition = alltrue([
      for t in data.tencentcloud_organization_list_targets_for_policy.minimal.list :
      t.uin != null && t.uin > 0 &&
      (t.related_type == 1 || t.related_type == 2) &&
      t.name != null && t.name != "" &&
      t.add_time != null
    ])
    error_message = "every returned target should carry uin > 0, related_type 1 or 2, non-empty name and add_time, got: ${jsonencode([for t in data.tencentcloud_organization_list_targets_for_policy.minimal.list : { uin = t.uin, related_type = t.related_type, name = t.name, add_time = t.add_time }])}"
  }

  # --- returned targets carry distinct (uin, related_type) pairs ---
  assert {
    condition = length(data.tencentcloud_organization_list_targets_for_policy.minimal.list) == length(distinct([
      for t in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${t.uin}-${t.related_type}"
    ]))
    error_message = "ListTargetsForPolicy must not return duplicate (uin, related_type) entries, got: ${jsonencode([for t in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${t.uin}-${t.related_type}"])}"
  }

  # --- a freshly created policy by this test has no attached target yet ---
  assert {
    condition     = !output.use_self_policy || length(data.tencentcloud_organization_list_targets_for_policy.minimal.list) == 0
    error_message = "the freshly created policy ${output.policy_id} should have no associated target, got: ${jsonencode(data.tencentcloud_organization_list_targets_for_policy.minimal.list)}"
  }
}

run "query_with_filters" {
  command = apply

  # --- identity ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.id != null && data.tencentcloud_organization_list_targets_for_policy.full.id != ""
    error_message = "the filtered data source id should be a non-empty random token, got: ${data.tencentcloud_organization_list_targets_for_policy.full.id}"
  }

  # --- configured inputs are echoed back into state unchanged ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.policy_id == output.policy_id && data.tencentcloud_organization_list_targets_for_policy.full.target_type == "All" && data.tencentcloud_organization_list_targets_for_policy.full.policy_type == var.policy_type
    error_message = "policy_id / target_type / policy_type should echo the configured values ${output.policy_id} / All / ${var.policy_type}, got: ${data.tencentcloud_organization_list_targets_for_policy.full.policy_id} / ${data.tencentcloud_organization_list_targets_for_policy.full.target_type} / ${data.tencentcloud_organization_list_targets_for_policy.full.policy_type}"
  }

  # --- omitted keyword stays null ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.keyword == null
    error_message = "keyword should stay null when only target_type / policy_type are configured"
  }

  # --- list is readable and every entry is well formed ---
  assert {
    condition = data.tencentcloud_organization_list_targets_for_policy.full.list != null && alltrue([
      for t in data.tencentcloud_organization_list_targets_for_policy.full.list :
      t.uin != null && t.uin > 0 &&
      (t.related_type == 1 || t.related_type == 2) &&
      t.name != null && t.name != "" &&
      t.add_time != null
    ])
    error_message = "list should be a readable list whose entries carry uin > 0, related_type 1 or 2, non-empty name and add_time, got: ${jsonencode(data.tencentcloud_organization_list_targets_for_policy.full.list)}"
  }

  # --- the filtered result is a subset of the unfiltered minimal query ---
  assert {
    condition = alltrue([
      for t in data.tencentcloud_organization_list_targets_for_policy.full.list :
      contains([
        for m in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${m.uin}-${m.related_type}"
      ], "${t.uin}-${t.related_type}")
    ])
    error_message = "the query with target_type=All / policy_type=${var.policy_type} must only return targets present in the minimal query, got filtered: ${jsonencode([for t in data.tencentcloud_organization_list_targets_for_policy.full.list : "${t.uin}-${t.related_type}"])} vs minimal: ${jsonencode([for m in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${m.uin}-${m.related_type}"])}"
  }
}

run "query_keyword_filter" {
  command = apply

  # --- identity ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.keyword_filter.id != null && data.tencentcloud_organization_list_targets_for_policy.keyword_filter.id != ""
    error_message = "the keyword-filtered data source id should be a non-empty random token, got: ${data.tencentcloud_organization_list_targets_for_policy.keyword_filter.id}"
  }

  # --- configured inputs are echoed back into state unchanged ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.keyword_filter.policy_id == output.policy_id && data.tencentcloud_organization_list_targets_for_policy.keyword_filter.keyword == var.keyword_no_match
    error_message = "policy_id / keyword should echo the configured values ${output.policy_id} / ${var.keyword_no_match}, got: ${data.tencentcloud_organization_list_targets_for_policy.keyword_filter.policy_id} / ${data.tencentcloud_organization_list_targets_for_policy.keyword_filter.keyword}"
  }

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.keyword_filter.target_type == null && data.tencentcloud_organization_list_targets_for_policy.keyword_filter.policy_type == null
    error_message = "target_type / policy_type should stay null when only keyword is configured"
  }

  # --- list is readable; the keyword narrows (never widens) the result set ---
  assert {
    condition = data.tencentcloud_organization_list_targets_for_policy.keyword_filter.list != null && alltrue([
      for t in data.tencentcloud_organization_list_targets_for_policy.keyword_filter.list :
      contains([
        for m in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${m.uin}-${m.related_type}"
      ], "${t.uin}-${t.related_type}")
    ])
    error_message = "the keyword-filtered query must only return targets present in the minimal query, got: ${jsonencode([for t in data.tencentcloud_organization_list_targets_for_policy.keyword_filter.list : "${t.uin}-${t.related_type}"])}"
  }
}

run "query_repeat_stability" {
  command = apply

  # --- identity: both reads mint a non-empty random token ---
  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.id != null && data.tencentcloud_organization_list_targets_for_policy.minimal.id != "" && data.tencentcloud_organization_list_targets_for_policy.minimal_again.id != null && data.tencentcloud_organization_list_targets_for_policy.minimal_again.id != ""
    error_message = "both repeated reads should produce non-empty random token ids, got: ${data.tencentcloud_organization_list_targets_for_policy.minimal.id} / ${data.tencentcloud_organization_list_targets_for_policy.minimal_again.id}"
  }

  # --- repeatability: two consecutive reads return the same target set ---
  assert {
    condition = toset([
      for t in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${t.uin}-${t.related_type}-${t.name}-${t.add_time}"
      ]) == toset([
      for t in data.tencentcloud_organization_list_targets_for_policy.minimal_again.list : "${t.uin}-${t.related_type}-${t.name}-${t.add_time}"
    ])
    error_message = "two consecutive ListTargetsForPolicy reads of the same policy should return the same targets, got: ${jsonencode([for t in data.tencentcloud_organization_list_targets_for_policy.minimal.list : "${t.uin}-${t.related_type}"])} vs ${jsonencode([for t in data.tencentcloud_organization_list_targets_for_policy.minimal_again.list : "${t.uin}-${t.related_type}"])}"
  }
}
