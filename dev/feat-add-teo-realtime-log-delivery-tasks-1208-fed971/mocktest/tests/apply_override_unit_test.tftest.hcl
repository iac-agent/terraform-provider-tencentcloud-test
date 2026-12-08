# Apply-level tests for the tencentcloud_teo_realtime_log_delivery_tasks_1208
# data source (DescribeRealtimeLogDeliveryTasks, TEO v2022-09-01).
#
# override_data replaces the data source result, so the provider Read is never
# executed against the cloud API. These runs only prove that the configuration
# is accepted by the provider in an apply cycle, that the mocked state id is
# written and that references / outputs over the computed
# realtime_log_delivery_tasks list resolve.
#
# Terraform 1.11 cannot build a list-of-object value for a framework
# ListNestedAttribute inside override_data (it always yields a tuple and then
# fails with "expected object type, found tuple"), so realtime_log_delivery_tasks
# is left unmocked and is asserted to be an empty list; the nested
# tasks -> custom_fields / log_format / cls / ... mapping is covered by the Go
# unit tests in the provider repository.

override_data {
  target = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal
  values = {
    id      = "mock-teo-realtime-log-delivery-tasks-minimal"
    zone_id = "zone-mock1208"
  }
}

override_data {
  target = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered
  values = {
    id      = "mock-teo-realtime-log-delivery-tasks-filtered"
    zone_id = "zone-mock1208"
    filters = [
      {
        name   = "task-type"
        values = ["cls"]
        fuzzy  = false
      }
    ]
  }
}

override_data {
  target = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter
  values = {
    id      = "mock-teo-realtime-log-delivery-tasks-multi"
    zone_id = "zone-mock1208"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal.id == "mock-teo-realtime-log-delivery-tasks-minimal"
    error_message = "the data source id should be the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal.zone_id == "zone-mock1208" && length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal.realtime_log_delivery_tasks) == 0 && output.minimal_task_count == 0
    error_message = "zone_id must be preserved in state and an unmocked result must map to an empty task list / count output"
  }
}

run "apply_filtered_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.id == "mock-teo-realtime-log-delivery-tasks-filtered"
    error_message = "the filtered data source id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters) == 1 && data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].name == "task-type" && length(output.filtered_task_ids) == 0 && length(output.filtered_delivery_statuses) == 0
    error_message = "the configured filter must be kept in state and the task_id / delivery_status projections over an empty task list must resolve"
  }
}

run "apply_multi_filter_query" {
  command = apply

  variables {
    zone_id           = "zone-mock1208-var"
    task_name_pattern = ["tf-mock-task"]
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.id == "mock-teo-realtime-log-delivery-tasks-multi"
    error_message = "the multi-filter data source id should be the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.zone_id == "zone-mock1208-var" && length(output.multi_filter_entities) == 0
    error_message = "zone_id should come from var.zone_id and the flattened entity_list projection over an empty task list must resolve"
  }
}
