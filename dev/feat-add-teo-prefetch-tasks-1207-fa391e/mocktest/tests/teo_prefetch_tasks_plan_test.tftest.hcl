# Schema-level tests for the tencentcloud_teo_prefetch_tasks_1207 data source
# (DescribePrefetchTasks, TEO v2022-01-06).
#
# The provider is mocked so the data source Read never reaches the cloud API;
# Terraform still validates every argument of the configuration against the
# real provider schema, which is what these plan runs exercise.
mock_provider "tencentcloud" {}

# Every query input is Optional, so an empty block must be accepted.
run "plan_minimal_all_inputs_omitted" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.minimal.zone_id == null
    error_message = "zone_id should stay null when it is omitted"
  }
}

# Full query: zone_id interpolated from a variable, a time window and one
# advanced filter element.
run "plan_full_query_inputs" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.full.zone_id == var.zone_id
    error_message = "zone_id should be the interpolated zone_id variable"
  }

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.full.start_time == "2025-12-01T00:00:00+08:00" && data.tencentcloud_teo_prefetch_tasks_1207.full.end_time == "2025-12-07T23:59:59+08:00"
    error_message = "start_time / end_time should keep the configured time window"
  }

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.full.filters[0].name == "statuses"
    error_message = "filters[0].name should be the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.full.filters[0].values == tolist(["success"]) && data.tencentcloud_teo_prefetch_tasks_1207.full.filters[0].fuzzy == false
    error_message = "filters[0].values / filters[0].fuzzy should keep the configured value"
  }
}

# More than one filter element, with multiple filter values and fuzzy = true.
run "plan_multiple_filter_elements" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_prefetch_tasks_1207.multi_filter.filters) == 2
    error_message = "both configured filter elements should be accepted"
  }

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.multi_filter.filters[0].values == tolist(["processing", "success"]) && data.tencentcloud_teo_prefetch_tasks_1207.multi_filter.filters[0].fuzzy == false
    error_message = "filters[0] should keep the configured values / fuzzy"
  }

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.multi_filter.filters[1].name == "target" && data.tencentcloud_teo_prefetch_tasks_1207.multi_filter.filters[1].fuzzy == true
    error_message = "filters[1] should keep the configured name / fuzzy"
  }
}
