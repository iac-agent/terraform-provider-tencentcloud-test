provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_realtime_log_delivery_tasks_1208
# (DescribeRealtimeLogDeliveryTasks, TEO v2022-09-01).
#
# Required: zone_id (string).
# Optional: filters (list of { name, values (list(string)), fuzzy (bool) }).
# Computed: id (random token) + realtime_log_delivery_tasks (list of objects).
# ---------------------------------------------------------------------------

# Minimal query: only the Required zone_id is supplied, filters stay unset,
# i.e. "return every realtime log delivery task of this site".
data "tencentcloud_teo_realtime_log_delivery_tasks_1208" "minimal" {
  zone_id = "zone-mock1208"
}

# One filter element, mirroring the documented example (task-type = cls).
data "tencentcloud_teo_realtime_log_delivery_tasks_1208" "filtered" {
  zone_id = "zone-mock1208"

  filters = [
    {
      name   = "task-type"
      values = ["cls"]
      fuzzy  = false
    }
  ]
}

# Several filter elements, multiple filter values and fuzzy = true; zone_id and
# the task-name values come from input variables to exercise the variable
# interpolation path of the nested list-of-string argument.
data "tencentcloud_teo_realtime_log_delivery_tasks_1208" "multi_filter" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "entity-list"
      values = ["domain.example.com", "sid-2s69eb5wcms7"]
      fuzzy  = false
    },
    {
      name   = "task-name"
      values = var.task_name_pattern
      fuzzy  = true
    }
  ]
}

# Outputs: the projections below force Terraform to resolve the computed
# object types (realtime_log_delivery_tasks[].task_id, .entity_list,
# .delivery_status) at type-check time.
output "minimal_task_count" {
  description = "Number of tasks returned by the unfiltered query."
  value       = length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.minimal.realtime_log_delivery_tasks)
}

output "filtered_task_ids" {
  description = "Task ids returned by the task-type = cls query."
  value       = [for t in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.realtime_log_delivery_tasks : t.task_id]
}

output "filtered_delivery_statuses" {
  description = "Delivery statuses returned by the task-type = cls query."
  value       = [for t in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.realtime_log_delivery_tasks : t.delivery_status]
}

output "multi_filter_entities" {
  description = "Flattened entity_list projection over the multi-filter query result."
  value       = flatten([for t in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.multi_filter.realtime_log_delivery_tasks : t.entity_list])
}
