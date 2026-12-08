# Schema-level tests for the tencentcloud_teo_realtime_log_delivery_tasks_1208
# data source (DescribeRealtimeLogDeliveryTasks, TEO v2022-09-01).
#
# Authoritative data (IACP interface tree + provider schema):
#   zone_id                     string        Required
#   filters                     list(object)  Optional
#     - name                    string        Required (cloud) / Optional (schema)
#     - values                  list(string)  Required (cloud) / Optional (schema)
#     - fuzzy                   bool          Optional
#   id                          string        Computed (random token)
#   realtime_log_delivery_tasks list(object)  Computed
#     - task_id, task_name, delivery_status, task_type, entity_list, log_type,
#       area, fields, custom_fields, custom_expression_fields,
#       delivery_conditions, sample, log_format, cls, custom_endpoint, s3,
#       aws_s3, create_time, update_time
#
# mock_provider keeps the provider Read from reaching the cloud API while
# Terraform still validates every argument against the real provider schema,
# which is the part of a mock test that has real checking power.
mock_provider "tencentcloud" {}

# Minus case: filters is Optional, so omitting it must be accepted by plan.
run "plan_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal.zone_id == "zone-mock1208"
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal.filters == null
    error_message = "an omitted Optional filters must stay null and must not break the plan"
  }
}

# The Optional list(object) filters is accepted with its documented fields.
run "plan_with_single_filter" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters) == 1
    error_message = "one configured filter element should be accepted"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].name == "task-type" && data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].values == tolist(["cls"]) && data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].fuzzy == false
    error_message = "filters[0] must keep name / values as list(string) / fuzzy bool of the configured element"
  }
}

# Multiple filter elements, a multi-value filter and fuzzy = true, with the
# nested list(string) fed from an input variable.
run "plan_with_multiple_filters" {
  command = plan

  variables {
    zone_id           = "zone-mock1208-var"
    task_name_pattern = ["tf-mock-task", "tf-mock-task-2"]
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.zone_id == var.zone_id && length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.filters) == 2
    error_message = "zone_id should be the interpolated variable and both filter elements should be accepted"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.filters[0].values == tolist(["domain.example.com", "sid-2s69eb5wcms7"])
    error_message = "filters[0].values should keep the two configured entity values in order"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.filters[1].name == "task-name" && data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.filters[1].values == var.task_name_pattern && data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.filters[1].fuzzy == true
    error_message = "filters[1] should keep the variable-fed values and fuzzy = true"
  }
}
