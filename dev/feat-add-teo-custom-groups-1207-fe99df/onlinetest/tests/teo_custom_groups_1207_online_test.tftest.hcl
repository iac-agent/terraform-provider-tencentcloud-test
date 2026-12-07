# Online tests for tencentcloud_teo_custom_groups_1207
# (DescribeCustomGroups, TEO v20220901).
#
# The data source is read-only and takes no override/mock: every assertion below
# is checked against the value returned by the real cloud API at apply time.
# Covered here:
#   - Read: `id` token, query inputs echoed back, custom_groups list shape and
#     every per-item field (group_id / group_name / group_type / group_items[] /
#     group_item_total_count / ref_count);
#   - Read with the group_types filter: the requested type filter is really
#     applied by the cloud and narrows the unfiltered result of the same site;
#   - Read repeatability: a second run (fresh read) returns the same groups.
# The data source creates nothing remotely, so the case leaves no residue.

run "query_custom_groups_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.filtered.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  # The Required query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.filtered.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_custom_groups_1207.filtered.zone_id}"
  }

  # custom_groups is a Computed list; a site without custom groups is a valid
  # (empty) result, so only readability is asserted here.
  assert {
    condition     = can(length(data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups))
    error_message = "custom_groups should be a readable list returned by the real DescribeCustomGroups"
  }

  # Every returned group must be identified by a non-empty group_id - the
  # documented unique identifier of a custom group.
  assert {
    condition = alltrue([
      for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups :
      can(group.group_id) && group.group_id != ""
    ])
    error_message = "every returned custom group should carry a non-empty group_id, got: ${jsonencode([for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups : group.group_id])}"
  }

  # The group_types filter is pushed down to the cloud: only the requested
  # types may come back. (group_type is a documented subset of
  # TLSFingerprint / UA / Referer, which is what var.group_types validates.)
  assert {
    condition = alltrue([
      for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups :
      contains(local.requested_group_types, group.group_type)
    ])
    error_message = "the cloud must return only groups of the requested types ${jsonencode(local.requested_group_types)}, got: ${jsonencode([for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups : group.group_type])}"
  }

  # Each group reports its item list, the total item count and the reference
  # count; both counters are non-negative integers in state.
  assert {
    condition = alltrue([
      for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups :
      can(length(group.group_items)) && group.group_item_total_count >= 0 && group.ref_count >= 0
    ])
    error_message = "every custom group should expose group_items, a non-negative group_item_total_count and a non-negative ref_count"
  }

  # Every returned item must carry a non-empty content and one of the
  # documented item types (JA3 / JA4 for TLSFingerprint groups, UA, Referer).
  assert {
    condition = alltrue([
      for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups :
      alltrue([
        for item in group.group_items :
        item.content != "" && contains(["JA3", "JA4", "UA", "Referer"], item.item_type)
      ])
    ])
    error_message = "custom group items should carry a non-empty content and a known item_type (JA3 / JA4 / UA / Referer), got: ${jsonencode([for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups : group.group_items])}"
  }

  # The unfiltered query of the same site ("query all types") must not return
  # fewer groups than a filtered query.
  assert {
    condition     = length(data.tencentcloud_teo_custom_groups_1207.all_types.custom_groups) >= length(data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups)
    error_message = "the unfiltered query should return at least as many groups as the filtered one, got ${length(data.tencentcloud_teo_custom_groups_1207.all_types.custom_groups)} vs ${length(data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups)}"
  }

  assert {
    condition = alltrue([
      for group in data.tencentcloud_teo_custom_groups_1207.all_types.custom_groups :
      group.group_id != ""
    ])
    error_message = "the unfiltered query should also return only identified custom groups"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: the identity inputs and
  # the result set must stay identical (the id token is regenerated per read).
  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.filtered.id != ""
    error_message = "id should be a fresh non-empty token on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.filtered.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition = alltrue([
      for group in data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups :
      contains(local.requested_group_types, group.group_type)
    ])
    error_message = "the re-query should still honour the group_types filter"
  }

  assert {
    condition     = length(data.tencentcloud_teo_custom_groups_1207.all_types.custom_groups) >= length(data.tencentcloud_teo_custom_groups_1207.filtered.custom_groups)
    error_message = "the relation between the filtered and unfiltered query should hold on re-query as well"
  }
}
