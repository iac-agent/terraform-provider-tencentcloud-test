provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for the tencentcloud_waf_custom_page_rule data source
# (DescribeCustomPageRule, WAF v20180125, framework data source).
#
# The data source is read-only: it queries the rules that reference a WAF
# custom page (Required: page_id; Optional: filters = list of
# { name, values, exact_match }, documented filter names: Domain, RuleID) and
# maps the response RuleList[] ({ domain, type, rule_id, scene_id }) into state.
# `id` is a random token generated at read time (fwHelper.BuildToken()).
# Offset / Limit paging is handled inside the provider service loop and
# TotalCount is intentionally not exposed.
#
# Nothing is created remotely: the only pre-existing cloud object referenced is
# the WAF custom page given by var.page_id (dependency field page_id, injected
# as TF_VAR_page_id from the '01 execution prerequisites' dependency area). The
# page is only queried, never modified or deleted, so the case is fully
# destroyable and leaves no residue behind.
# ==============================================================================

locals {
  # Custom page queried by every read below. Supplied at execution time from the
  # dependency area (__dep__page_id -> TF_VAR_page_id); never hard-coded.
  page_id = var.page_id
}

# Unfiltered query: only the Required page_id argument is set, every Optional
# argument (filters) is omitted.
data "tencentcloud_waf_custom_page_rule" "all" {
  page_id = local.page_id

  lifecycle {
    precondition {
      condition     = length(trimspace(local.page_id)) > 0
      error_message = "page_id must be provided (dependency field page_id) with an existing WAF custom page ID such as 1765432101."
    }
  }
}

locals {
  all_rules = data.tencentcloud_waf_custom_page_rule.all.rule_list

  # Representative filter values taken from the real (unfiltered) result so the
  # filtered queries below are driven by real cloud data instead of any
  # hard-coded parameter value. When the page references no rule yet, a
  # non-matching placeholder is used and the value-dependent asserts are skipped.
  sample_domain  = try([for r in local.all_rules : r.domain if r.domain != ""][0], "")
  sample_rule_id = try([for r in local.all_rules : r.rule_id if r.rule_id != ""][0], "")

  has_sample_domain  = local.sample_domain != ""
  has_sample_rule_id = local.sample_rule_id != ""

  filter_domain  = local.has_sample_domain ? local.sample_domain : "tfagentflow-no-such-domain.invalid"
  filter_rule_id = local.has_sample_rule_id ? local.sample_rule_id : "1234567890"
}

# Filtered query: the documented `Domain` filter with exact_match = true.
data "tencentcloud_waf_custom_page_rule" "by_domain" {
  page_id = local.page_id

  filters = [
    {
      name        = "Domain"
      values      = [local.filter_domain]
      exact_match = true
    },
  ]
}

# Filtered query: the documented `RuleID` filter with exact_match = true.
data "tencentcloud_waf_custom_page_rule" "by_rule_id" {
  page_id = local.page_id

  filters = [
    {
      name        = "RuleID"
      values      = [local.filter_rule_id]
      exact_match = true
    },
  ]
}

# Filtered query with two filter conditions: the documented `Domain` filter in
# fuzzy mode (exact_match = false) combined with the `RuleID` filter in exact
# mode.
data "tencentcloud_waf_custom_page_rule" "by_domain_fuzzy_and_rule_id" {
  page_id = local.page_id

  filters = [
    {
      name        = "Domain"
      values      = [local.filter_domain]
      exact_match = false
    },
    {
      name        = "RuleID"
      values      = [local.filter_rule_id]
      exact_match = true
    },
  ]
}

output "all_datasource_id" {
  value = data.tencentcloud_waf_custom_page_rule.all.id
}

output "all_rules_count" {
  value = length(data.tencentcloud_waf_custom_page_rule.all.rule_list)
}

output "all_rule_domains" {
  value = [for r in data.tencentcloud_waf_custom_page_rule.all.rule_list : r.domain]
}

output "all_rule_keys" {
  value = [for r in data.tencentcloud_waf_custom_page_rule.all.rule_list : "${r.domain}|${r.type}|${coalesce(r.rule_id, "")}|${coalesce(r.scene_id, "")}"]
}

output "by_domain_rule_keys" {
  value = [for r in data.tencentcloud_waf_custom_page_rule.by_domain.rule_list : "${r.domain}|${r.type}|${coalesce(r.rule_id, "")}|${coalesce(r.scene_id, "")}"]
}

output "by_rule_id_rule_keys" {
  value = [for r in data.tencentcloud_waf_custom_page_rule.by_rule_id.rule_list : "${r.domain}|${r.type}|${coalesce(r.rule_id, "")}|${coalesce(r.scene_id, "")}"]
}

output "by_domain_fuzzy_and_rule_id_rule_keys" {
  value = [for r in data.tencentcloud_waf_custom_page_rule.by_domain_fuzzy_and_rule_id.rule_list : "${r.domain}|${r.type}|${coalesce(r.rule_id, "")}|${coalesce(r.scene_id, "")}"]
}

output "filter_domain" {
  value = local.filter_domain
}

output "filter_rule_id" {
  value = local.filter_rule_id
}

output "has_sample_domain" {
  value = local.has_sample_domain
}

output "has_sample_rule_id" {
  value = local.has_sample_rule_id
}
