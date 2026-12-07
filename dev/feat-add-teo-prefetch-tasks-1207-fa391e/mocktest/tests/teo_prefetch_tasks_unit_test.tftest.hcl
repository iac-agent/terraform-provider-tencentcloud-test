# Apply-level tests for the tencentcloud_teo_prefetch_tasks_1207 data source.
#
# override_data replaces the data source result, so the provider Read is never
# executed against the cloud API. These runs only prove that the configuration
# is accepted by the provider in an apply cycle and that references to the
# computed tasks list and the outputs resolve.
#
# Terraform 1.11 cannot build a list-of-object value for a framework
# ListNestedAttribute inside override_data (it always yields a tuple and fails
# with "expected object type, found tuple"), so `tasks` is not mocked here and
# stays an empty list; the per-element mapping is covered by the Go unit tests
# in the provider repository.

override_data {
  target = data.tencentcloud_teo_prefetch_tasks_1207.minimal
  values = {
    id = "mock-teo-prefetch-tasks-minimal"
  }
}

override_data {
  target = data.tencentcloud_teo_prefetch_tasks_1207.full
  values = {
    id         = "mock-teo-prefetch-tasks-full"
    zone_id    = "zone-mock-0001"
    start_time = "2025-12-01T00:00:00+08:00"
    end_time   = "2025-12-07T23:59:59+08:00"
    filters = [
      {
        name   = "statuses"
        values = ["success"]
        fuzzy  = false
      }
    ]
  }
}

override_data {
  target = data.tencentcloud_teo_prefetch_tasks_1207.multi_filter
  values = {
    id      = "mock-teo-prefetch-tasks-multi-filter"
    zone_id = "zone-mock-0001"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.minimal.id == "mock-teo-prefetch-tasks-minimal"
    error_message = "the data source id should be the mocked token"
  }

  assert {
    condition     = output.minimal_task_count == 0
    error_message = "the unfiltered query output should resolve to an empty task count"
  }
}

run "apply_full_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.full.id == "mock-teo-prefetch-tasks-full"
    error_message = "the filtered data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_prefetch_tasks_1207.full.zone_id == "zone-mock-0001"
    error_message = "zone_id should keep the configured site id"
  }

  assert {
    condition     = length(output.full_task_ids) == 0
    error_message = "the job_id projection over tasks should resolve"
  }
}
