# Online tests for the tencentcloud_organization_list_policies_for_target data
# source (ListPoliciesForTarget, organization v20210331).
#
# No override_data / mock values are used: every run block queries the real
# cloud API and asserts the actual ListPoliciesForTarget response. The data
# source is read-only; nothing is created, so nothing is left behind and no
# existing cloud resource is modified or deleted.
#
# The queried target is either the dependency field target_id (node ID or
# member account UIN among the execution account's organization) or the
# OwnerUIN of the execution credentials when target_id is left empty.
#
# Covered here:
#   - Read (minimal: only the Required target_id): state id token non-empty,
#     target_id echoed, Optional policy_type / keyword stay null, `list` is a
#     readable list whose entries carry the full nested attribute set;
#   - Read with policy_type = SERVICE_CONTROL_POLICY: same result set as the
#     minimal query (the API defaults to SERVICE_CONTROL_POLICY);
#   - Read with policy_type = TAG_POLICY;
#   - Read with keyword filter sampled from the real unfiltered result (when
#     the target has no attached policy, the filtered result may be empty);
#   - Repeatability: a second apply re-reads the same queries and the result
#     set size stays identical (the random state id token is regenerated).

run "query_minimal" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.id != null && data.tencentcloud_organization_list_policies_for_target.minimal.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_organization_list_policies_for_target.minimal.id}"
  }

  # --- Required argument echoed; Optional arguments stay null when omitted ---
  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.target_id == local.target_id
    error_message = "target_id should echo the configured organization target id, got: ${data.tencentcloud_organization_list_policies_for_target.minimal.target_id}"
  }

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.policy_type == null && data.tencentcloud_organization_list_policies_for_target.minimal.keyword == null
    error_message = "omitted Optional arguments policy_type / keyword should stay null in state"
  }

  # --- list is always a readable list (an empty result is valid) ---
  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.list != null && can(length(data.tencentcloud_organization_list_policies_for_target.minimal.list))
    error_message = "list should be a readable Computed list returned by ListPoliciesForTarget"
  }

  # --- every returned policy item exposes the full nested attribute set ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_organization_list_policies_for_target.minimal.list :
      can(item.strategy_id) && can(item.strategy_name) && can(item.remark) &&
      can(item.uin) && can(item.type) && can(item.add_time) &&
      can(item.update_time) && can(item.name) && can(item.attach_time)
    ])
    error_message = "every policy item should expose strategy_id, strategy_name, remark, uin, type, add_time, update_time, name, attach_time"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_organization_list_policies_for_target.minimal.list :
      item.strategy_id != null && item.strategy_id > 0
    ])
    error_message = "every returned policy should carry a positive strategy_id"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_organization_list_policies_for_target.minimal.list :
      item.strategy_name != null && item.strategy_name != ""
    ])
    error_message = "every returned policy should carry a non-empty strategy_name"
  }

  # --- outputs resolve to the read state ---
  assert {
    condition     = output.minimal_id == data.tencentcloud_organization_list_policies_for_target.minimal.id && output.minimal_target_id == local.target_id
    error_message = "outputs minimal_id / minimal_target_id should resolve to the read state values"
  }
}

run "query_scp_default_equivalent" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.scp.id != "" && data.tencentcloud_organization_list_policies_for_target.scp.id != data.tencentcloud_organization_list_policies_for_target.minimal.id
    error_message = "each data source read should generate its own non-empty random state token"
  }

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.scp.policy_type == "SERVICE_CONTROL_POLICY"
    error_message = "explicit policy_type SERVICE_CONTROL_POLICY should be echoed back, got: ${data.tencentcloud_organization_list_policies_for_target.scp.policy_type}"
  }

  # The minimal query omits policy_type, which the API documents to default to
  # SERVICE_CONTROL_POLICY: both reads must return the same number of policies.
  assert {
    condition     = length(data.tencentcloud_organization_list_policies_for_target.scp.list) == length(data.tencentcloud_organization_list_policies_for_target.minimal.list)
    error_message = "omitting policy_type should be equivalent to SERVICE_CONTROL_POLICY: minimal returned ${length(data.tencentcloud_organization_list_policies_for_target.minimal.list)} policies, explicit SERVICE_CONTROL_POLICY returned ${length(data.tencentcloud_organization_list_policies_for_target.scp.list)}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_organization_list_policies_for_target.scp.list :
      item.strategy_id != null && item.strategy_id > 0 && item.type != null
    ])
    error_message = "every SERVICE_CONTROL_POLICY item should carry a positive strategy_id and a non-null association type"
  }
}

run "query_tag_policy" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.tag_policy.id != ""
    error_message = "data source id should be a non-empty random token for the TAG_POLICY query"
  }

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.tag_policy.policy_type == "TAG_POLICY" && data.tencentcloud_organization_list_policies_for_target.tag_policy.target_id == local.target_id
    error_message = "TAG_POLICY query should echo policy_type = TAG_POLICY and the configured target_id"
  }

  # A target may have no tag policy attached: an empty list is a valid answer.
  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.tag_policy.list != null && can(length(data.tencentcloud_organization_list_policies_for_target.tag_policy.list))
    error_message = "TAG_POLICY query should return a readable list (empty list is valid)"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_organization_list_policies_for_target.tag_policy.list :
      item.strategy_id != null && item.strategy_id > 0 && item.strategy_name != null && item.strategy_name != ""
    ])
    error_message = "every returned TAG_POLICY item should carry a positive strategy_id and a non-empty strategy_name"
  }
}

run "query_by_keyword" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.by_keyword.id != "" && data.tencentcloud_organization_list_policies_for_target.by_keyword.keyword == local.sample_keyword
    error_message = "by_keyword query should generate a non-empty state token and echo the configured keyword"
  }

  assert {
    condition     = length(data.tencentcloud_organization_list_policies_for_target.by_keyword.list) <= length(data.tencentcloud_organization_list_policies_for_target.minimal.list)
    error_message = "the keyword-filtered result cannot exceed the unfiltered result set: filtered ${length(data.tencentcloud_organization_list_policies_for_target.by_keyword.list)}, unfiltered ${length(data.tencentcloud_organization_list_policies_for_target.minimal.list)}"
  }

  # When the unfiltered result contained a policy, searching by its name must
  # still return at least one policy (fuzzy match on the policy name).
  assert {
    condition     = !local.has_sample || length(data.tencentcloud_organization_list_policies_for_target.by_keyword.list) > 0
    error_message = "searching by keyword '${local.sample_keyword}' sampled from the unfiltered result should return at least one policy"
  }

  assert {
    condition = !local.has_sample || anytrue([
      for item in data.tencentcloud_organization_list_policies_for_target.by_keyword.list :
      item.strategy_name != null && lower(item.strategy_name) == lower(local.sample_keyword)
    ])
    error_message = "the keyword-filtered result should include the sampled policy named '${local.sample_keyword}'"
  }
}

run "query_repeatable" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.id != "" && data.tencentcloud_organization_list_policies_for_target.minimal.list != null
    error_message = "re-reading the minimal query should generate a fresh non-empty state token and return a readable list"
  }

  assert {
    condition     = length(data.tencentcloud_organization_list_policies_for_target.scp.list) == length(data.tencentcloud_organization_list_policies_for_target.minimal.list)
    error_message = "the SERVICE_CONTROL_POLICY query should stay consistent with the minimal query across repeated reads: ${length(data.tencentcloud_organization_list_policies_for_target.scp.list)} vs ${length(data.tencentcloud_organization_list_policies_for_target.minimal.list)}"
  }

  assert {
    condition     = output.minimal_list_size == length(data.tencentcloud_organization_list_policies_for_target.minimal.list)
    error_message = "output minimal_list_size should match the freshly read list length"
  }
}
