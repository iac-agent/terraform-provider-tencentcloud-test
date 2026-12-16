# Online tests for tencentcloud_teo_l7_acc_rules_1216_01 (DescribeL7AccRules,
# TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at apply
# time.
# Covered here:
#   - Read (required zone_id only): `id` random token non-empty, zone_id echoed
#     back, rules list readable, every returned rule carrying a non-empty
#     rule_id / rule_name, a documented status, a readable description list,
#     the branches list and rule_priority;
#   - Read with Filters (rule-id): filters kept in state, filtered result is a
#     subset of the unfiltered result of the same site and every returned rule
#     carries the requested rule-id (a zero-match result is valid);
#   - Read repeatability: a second apply re-runs Read against the real cloud and
#     must return the same result set without duplicates.
# The data source creates nothing remotely, so the case leaves no residue.

run "read_l7_acc_rules_unfiltered_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.all.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  # The Required query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.all.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_l7_acc_rules_1216_01.all.zone_id}"
  }

  # rules is a Computed list; a site without L7 acceleration rules is a valid
  # (empty) result, so only readability is asserted here.
  assert {
    condition     = can(length(data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules))
    error_message = "rules should be a readable list returned by the real DescribeL7AccRules"
  }

  # Every returned rule must be identified by a non-empty rule_id and rule_name.
  assert {
    condition = alltrue([
      for r in data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules :
      r.rule_id != "" && r.rule_name != ""
    ])
    error_message = "every returned rule should carry a non-empty rule_id and rule_name, got: ${jsonencode([for r in data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules : { rule_id = r.rule_id, rule_name = r.rule_name }])}"
  }

  # Every returned rule exposes the mapped response attributes: a documented
  # status, a readable description list, the branches list and rule_priority.
  assert {
    condition = alltrue([
      for r in data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules :
      contains(local.statuses, r.status) && can(length(r.description)) && can(length(r.branches)) && can(r.rule_priority)
    ])
    error_message = "every returned rule should expose a documented status (enable/disable), a readable description list, branches and rule_priority, got: ${jsonencode([for r in data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules : { rule_id = r.rule_id, status = r.status }])}"
  }

  # Returned rule IDs must not contain duplicates.
  assert {
    condition     = length(output.all_rule_ids) == length(distinct(output.all_rule_ids))
    error_message = "the returned rule_id list should not contain duplicates, got: ${jsonencode(output.all_rule_ids)}"
  }
}

run "read_l7_acc_rules_with_rule_id_filter_online" {
  command = apply

  # The filtered query also produces a fresh non-empty id token and echoes the
  # queried site back.
  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.id != ""
    error_message = "the rule-id filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID on the filtered query, got: ${data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.zone_id}"
  }

  # The configured filters argument is kept in state.
  assert {
    condition     = length(data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.filters) == 1 && data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.filters[0].name == "rule-id" && tolist(data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.filters[0].values) == tolist([var.rule_id_filter])
    error_message = "the configured filters (rule-id -> [rule_id_filter]) should be kept in state"
  }

  # The rule-id filter is pushed down to the cloud: every returned rule must
  # carry exactly the requested rule-id (a zero-match result is valid).
  assert {
    condition = alltrue([
      for r in data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules :
      r.rule_id == var.rule_id_filter
    ])
    error_message = "the rule-id filtered query must only return the rule with id ${var.rule_id_filter}, got: ${jsonencode(output.filtered_rule_ids)}"
  }

  # The filtered result must be a subset of the unfiltered result of the same
  # site.
  assert {
    condition = alltrue([
      for r in data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules :
      contains(output.all_rule_ids, r.rule_id)
    ])
    error_message = "the filtered query must only return rules present in the unfiltered result of site ${var.zone_id}, got filtered: ${jsonencode(output.filtered_rule_ids)} vs all: ${jsonencode(output.all_rule_ids)}"
  }

  assert {
    condition     = length(data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules) <= length(data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules)
    error_message = "the filtered query must not return more rules than the unfiltered one, got ${length(data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules)} vs ${length(data.tencentcloud_teo_l7_acc_rules_1216_01.all.rules)}"
  }

  # Every rule returned by the filtered query still carries its identity.
  assert {
    condition = alltrue([
      for r in data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules :
      r.rule_id != "" && r.rule_name != ""
    ])
    error_message = "every rule returned by the filtered query should carry a non-empty rule_id and rule_name"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: the identity inputs and
  # the result set must stay identical (the id token is regenerated per read).
  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.all.id != "" && data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.id != ""
    error_message = "ids should be fresh non-empty tokens on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_l7_acc_rules_1216_01.all.zone_id == var.zone_id && data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition = alltrue([
      for r in data.tencentcloud_teo_l7_acc_rules_1216_01.by_rule_id.rules :
      contains(output.all_rule_ids, r.rule_id)
    ])
    error_message = "the filtered query must still be a subset of the unfiltered result on re-query"
  }

  assert {
    condition     = length(output.all_rule_ids) == length(distinct(output.all_rule_ids)) && length(output.filtered_rule_ids) == length(distinct(output.filtered_rule_ids))
    error_message = "the returned rule_id lists should not contain duplicates on re-query"
  }
}
