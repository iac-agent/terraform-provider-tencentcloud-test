# Mock tests for the tencentcloud_alb_target_groups data source
# (DescribeTargetGroups, ALB v2025-10-30).
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with
# "expected object type, found tuple"; function calls such as tolist() are
# rejected inside override values). This was reproduced on Terraform 1.11 /
# 1.13 / 1.17 and is independent of the provider, so target_groups is not
# mocked explicitly and stays an empty list — the same convention the existing
# mock tests in this repository use (csip / tdmysql / ags / monitor data
# sources). The element mapping is covered by the Go unit tests in the provider
# repository (data_source_tc_alb_target_groups_test.go).
#
# What is asserted here:
#   - the computed id is the mocked random token (BuildToken);
#   - the query inputs (filters / target_group_ids) survive plan+apply and stay
#     null when the configuration omits them;
#   - the list output is an empty (non-null) list when it cannot be mocked.

override_data {
  target = data.tencentcloud_alb_target_groups.all
  values = {
    id = "mock-target-groups-all"
  }
}

override_data {
  target = data.tencentcloud_alb_target_groups.filtered
  values = {
    id = "mock-target-groups-filtered"
  }
}

override_data {
  target = data.tencentcloud_alb_target_groups.by_ids
  values = {
    id = "mock-target-groups-by-ids"
  }
}

run "query_all_target_groups" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_target_groups.all.id == "mock-target-groups-all"
    error_message = "data source id should be the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_alb_target_groups.all.filters == null && data.tencentcloud_alb_target_groups.all.target_group_ids == null
    error_message = "filters / target_group_ids should stay null when the configuration omits them (no filtering requested)"
  }

  assert {
    condition     = length(data.tencentcloud_alb_target_groups.all.target_groups) == 0
    error_message = "target_groups should be an empty (non-null) list when it is not mockable via override_data"
  }
}

run "query_filtered_target_groups" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_target_groups.filtered.id == "mock-target-groups-filtered"
    error_message = "filtered data source id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_alb_target_groups.filtered.filters) == 2 && data.tencentcloud_alb_target_groups.filtered.filters[0].name == "TargetGroupName" && data.tencentcloud_alb_target_groups.filtered.filters[1].name == "Protocol"
    error_message = "filters should keep the two configured filter names (TargetGroupName / Protocol)"
  }

  assert {
    condition     = data.tencentcloud_alb_target_groups.filtered.filters[0].values == tolist(["tf-mock-tg"]) && data.tencentcloud_alb_target_groups.filtered.filters[1].values == tolist(["HTTP"])
    error_message = "each filter should keep its configured values list"
  }

  assert {
    condition     = data.tencentcloud_alb_target_groups.filtered.target_group_ids == null
    error_message = "target_group_ids should stay null when only filters are configured"
  }
}

run "query_target_groups_by_ids" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_target_groups.by_ids.id == "mock-target-groups-by-ids"
    error_message = "by-ids data source id should be the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_alb_target_groups.by_ids.target_group_ids == tolist(["lbtg-0zrnc9qa", "lbtg-0zrnc9qb"])
    error_message = "target_group_ids should keep the configured id list in order"
  }

  assert {
    condition     = data.tencentcloud_alb_target_groups.by_ids.filters == null
    error_message = "filters should stay null when only target_group_ids are configured"
  }

  assert {
    condition     = length(data.tencentcloud_alb_target_groups.by_ids.target_groups) == 0
    error_message = "target_groups should be an empty (non-null) list when it is not mockable via override_data"
  }
}
