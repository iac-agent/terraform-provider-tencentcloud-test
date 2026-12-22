# Online tests for the tencentcloud_waf_custom_page_rule data source
# (DescribeCustomPageRule, WAF v20180125).
#
# No override_data / mock values are used: every run block reads against the
# real cloud and asserts what DescribeCustomPageRule returns. The data source is
# read-only — it queries the rules referenced by the custom page given by
# var.page_id (dependency field page_id) and creates nothing remotely, so
# `terraform test` leaves no residue behind and nothing needs to be destroyed.
#
# Covered here:
#   - Read (required page_id only, filters omitted): the state `id` token is
#     non-empty, page_id is echoed back, filters stays null, rule_list is a
#     readable list and every returned rule is well-formed with no duplicates;
#   - Read with the documented `Domain` filter (exact_match = true): the filter
#     block is kept in state and the result is a subset of the unfiltered result;
#   - Read with the documented `RuleID` filter (exact_match = true): the filter
#     block is kept in state and the result is a subset of the unfiltered result;
#   - Read with two filters (Domain fuzzy + RuleID exact): both filter blocks are
#     kept in state and the result is a subset of the unfiltered result;
#   - Read repeatability: a second apply re-runs Read against the real cloud and
#     must return the same rule set (order-insensitive) without duplicates.

run "read_custom_page_rules_all" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.all.id != null && data.tencentcloud_waf_custom_page_rule.all.id != ""
    error_message = "id should be a non-empty random token generated at read time, got: ${data.tencentcloud_waf_custom_page_rule.all.id}"
  }

  # --- the required query input is echoed back, the Optional one stays null ---
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.all.page_id == var.page_id
    error_message = "page_id should be the queried custom page ID, got: ${data.tencentcloud_waf_custom_page_rule.all.page_id}"
  }

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.all.filters == null
    error_message = "the omitted Optional filters should stay null in state, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.all.filters)}"
  }

  # --- rule_list is always a readable list (an empty result is valid) ---
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.all.rule_list != null && can(length(data.tencentcloud_waf_custom_page_rule.all.rule_list))
    error_message = "rule_list should be a readable Computed list returned by DescribeCustomPageRule"
  }

  # --- every rule returned by the cloud is well-formed ---
  assert {
    condition = alltrue([
      for r in data.tencentcloud_waf_custom_page_rule.all.rule_list :
      coalesce(r.domain, "") != "" || coalesce(r.rule_id, "") != ""
    ])
    error_message = "each rule referenced by the page should carry a domain or a rule_id, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.all.rule_list)}"
  }

  assert {
    condition = alltrue([
      for r in data.tencentcloud_waf_custom_page_rule.all.rule_list :
      contains(["domain", "bot", "api_limit", "applet", "acl", "cc"], coalesce(r.type, ""))
    ])
    error_message = "each rule type should be one of the documented values (domain, bot, api_limit, applet, acl, cc), got: ${jsonencode([for r in data.tencentcloud_waf_custom_page_rule.all.rule_list : r.type])}"
  }

  # --- the returned list must not contain duplicate rules ---
  assert {
    condition     = length(output.all_rule_keys) == length(distinct(output.all_rule_keys))
    error_message = "the returned rule list should not contain duplicates, got: ${jsonencode(output.all_rule_keys)}"
  }

  # --- outputs reflect the read-back state ---
  assert {
    condition     = output.all_datasource_id == data.tencentcloud_waf_custom_page_rule.all.id && output.all_rules_count == length(data.tencentcloud_waf_custom_page_rule.all.rule_list)
    error_message = "outputs should mirror the data source state, got id=${output.all_datasource_id} count=${output.all_rules_count}"
  }
}

run "read_custom_page_rules_filtered_by_domain" {
  command = apply

  # --- identity and echoed inputs ---
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.by_domain.id != null && data.tencentcloud_waf_custom_page_rule.by_domain.id != "" && data.tencentcloud_waf_custom_page_rule.by_domain.page_id == var.page_id
    error_message = "the Domain filtered query should produce a non-empty id token and echo page_id, got id=${data.tencentcloud_waf_custom_page_rule.by_domain.id} page_id=${data.tencentcloud_waf_custom_page_rule.by_domain.page_id}"
  }

  # --- the configured Domain filter (exact match) is kept in state ---
  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.by_domain.filters) == 1 && data.tencentcloud_waf_custom_page_rule.by_domain.filters[0].name == "Domain" && tolist(data.tencentcloud_waf_custom_page_rule.by_domain.filters[0].values) == tolist([output.filter_domain]) && data.tencentcloud_waf_custom_page_rule.by_domain.filters[0].exact_match == true
    error_message = "the configured Domain filter (values + exact_match = true) should be kept in state, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.by_domain.filters)}"
  }

  # --- the filter is pushed down: the result is a subset of the unfiltered read ---
  assert {
    condition = alltrue([
      for k in output.by_domain_rule_keys :
      contains(output.all_rule_keys, k)
    ])
    error_message = "the Domain filtered query must only return rules present in the unfiltered result of page ${var.page_id}, got filtered: ${jsonencode(output.by_domain_rule_keys)} vs all: ${jsonencode(output.all_rule_keys)}"
  }

  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.by_domain.rule_list) <= length(data.tencentcloud_waf_custom_page_rule.all.rule_list)
    error_message = "the Domain filtered query must not return more rules than the unfiltered one, got ${length(data.tencentcloud_waf_custom_page_rule.by_domain.rule_list)} vs ${length(data.tencentcloud_waf_custom_page_rule.all.rule_list)}"
  }

  # --- when the page references at least one rule, the exact-match Domain
  #     filter must only return rules of that domain ---
  assert {
    condition = !output.has_sample_domain || alltrue([
      for r in data.tencentcloud_waf_custom_page_rule.by_domain.rule_list :
      coalesce(r.domain, "") == output.filter_domain
    ])
    error_message = "the Domain filter with exact_match = true must only return rules whose domain equals ${output.filter_domain}, got: ${jsonencode([for r in data.tencentcloud_waf_custom_page_rule.by_domain.rule_list : r.domain])}"
  }
}

run "read_custom_page_rules_filtered_by_rule_id" {
  command = apply

  # --- identity and echoed inputs ---
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.by_rule_id.id != null && data.tencentcloud_waf_custom_page_rule.by_rule_id.id != "" && data.tencentcloud_waf_custom_page_rule.by_rule_id.page_id == var.page_id
    error_message = "the RuleID filtered query should produce a non-empty id token and echo page_id, got id=${data.tencentcloud_waf_custom_page_rule.by_rule_id.id} page_id=${data.tencentcloud_waf_custom_page_rule.by_rule_id.page_id}"
  }

  # --- the configured RuleID filter (exact match) is kept in state ---
  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.by_rule_id.filters) == 1 && data.tencentcloud_waf_custom_page_rule.by_rule_id.filters[0].name == "RuleID" && tolist(data.tencentcloud_waf_custom_page_rule.by_rule_id.filters[0].values) == tolist([output.filter_rule_id]) && data.tencentcloud_waf_custom_page_rule.by_rule_id.filters[0].exact_match == true
    error_message = "the configured RuleID filter (values + exact_match = true) should be kept in state, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.by_rule_id.filters)}"
  }

  # --- the filter is pushed down: the result is a subset of the unfiltered read ---
  assert {
    condition = alltrue([
      for k in output.by_rule_id_rule_keys :
      contains(output.all_rule_keys, k)
    ])
    error_message = "the RuleID filtered query must only return rules present in the unfiltered result of page ${var.page_id}, got filtered: ${jsonencode(output.by_rule_id_rule_keys)} vs all: ${jsonencode(output.all_rule_keys)}"
  }

  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.by_rule_id.rule_list) <= length(data.tencentcloud_waf_custom_page_rule.all.rule_list)
    error_message = "the RuleID filtered query must not return more rules than the unfiltered one, got ${length(data.tencentcloud_waf_custom_page_rule.by_rule_id.rule_list)} vs ${length(data.tencentcloud_waf_custom_page_rule.all.rule_list)}"
  }

  # --- when the page references at least one rule with a rule_id, the
  #     exact-match RuleID filter must only return that rule ---
  assert {
    condition = !output.has_sample_rule_id || alltrue([
      for r in data.tencentcloud_waf_custom_page_rule.by_rule_id.rule_list :
      coalesce(r.rule_id, "") == output.filter_rule_id
    ])
    error_message = "the RuleID filter with exact_match = true must only return rules whose rule_id equals ${output.filter_rule_id}, got: ${jsonencode([for r in data.tencentcloud_waf_custom_page_rule.by_rule_id.rule_list : r.rule_id])}"
  }
}

run "read_custom_page_rules_with_two_filters" {
  command = apply

  # --- identity and echoed inputs ---
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.id != null && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.id != "" && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.page_id == var.page_id
    error_message = "the two-filter query should produce a non-empty id token and echo page_id, got id=${data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.id} page_id=${data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.page_id}"
  }

  # --- both configured filter blocks are kept in state ---
  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters) == 2 && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters[0].name == "Domain" && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters[0].exact_match == false && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters[1].name == "RuleID" && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters[1].exact_match == true
    error_message = "the two configured filters (Domain fuzzy + RuleID exact) should be kept in state, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters)}"
  }

  assert {
    condition     = tolist(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters[0].values) == tolist([output.filter_domain]) && tolist(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters[1].values) == tolist([output.filter_rule_id])
    error_message = "the configured filter values should be kept in state, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.filters)}"
  }

  # --- the combined query is a subset of the unfiltered read ---
  assert {
    condition = alltrue([
      for k in output.by_domain_fuzzy_and_rule_id_rule_keys :
      contains(output.all_rule_keys, k)
    ])
    error_message = "the two-filter query must only return rules present in the unfiltered result of page ${var.page_id}, got filtered: ${jsonencode(output.by_domain_fuzzy_and_rule_id_rule_keys)} vs all: ${jsonencode(output.all_rule_keys)}"
  }

  assert {
    condition     = length(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.rule_list) <= length(data.tencentcloud_waf_custom_page_rule.all.rule_list)
    error_message = "the two-filter query must not return more rules than the unfiltered one, got ${length(data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.rule_list)} vs ${length(data.tencentcloud_waf_custom_page_rule.all.rule_list)}"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: identity inputs and the
  # returned rule set must stay identical (the id token is regenerated per read).
  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.all.id != "" && data.tencentcloud_waf_custom_page_rule.by_domain.id != "" && data.tencentcloud_waf_custom_page_rule.by_rule_id.id != "" && data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.id != ""
    error_message = "ids should be fresh non-empty tokens on re-query"
  }

  assert {
    condition     = data.tencentcloud_waf_custom_page_rule.all.page_id == var.page_id && data.tencentcloud_waf_custom_page_rule.all.filters == null
    error_message = "page_id should still be the queried custom page ID and filters should stay null on re-query"
  }

  assert {
    condition     = output.all_rules_count == run.read_custom_page_rules_all.all_rules_count
    error_message = "the number of rules referenced by page ${var.page_id} should be stable across re-reads, got ${output.all_rules_count} vs ${run.read_custom_page_rules_all.all_rules_count}"
  }

  assert {
    condition     = join(",", sort(output.all_rule_keys)) == join(",", sort(run.read_custom_page_rules_all.all_rule_keys))
    error_message = "the rule set of page ${var.page_id} should be stable across re-reads, got: ${jsonencode(output.all_rule_keys)} vs ${jsonencode(run.read_custom_page_rules_all.all_rule_keys)}"
  }

  assert {
    condition     = length(output.all_rule_keys) == length(distinct(output.all_rule_keys))
    error_message = "the re-queried rule list should not contain duplicates, got: ${jsonencode(output.all_rule_keys)}"
  }

  assert {
    condition = alltrue([
      for r in data.tencentcloud_waf_custom_page_rule.all.rule_list :
      coalesce(r.domain, "") != "" || coalesce(r.rule_id, "") != ""
    ])
    error_message = "every re-queried rule should still carry a domain or a rule_id, got: ${jsonencode(data.tencentcloud_waf_custom_page_rule.all.rule_list)}"
  }
}
