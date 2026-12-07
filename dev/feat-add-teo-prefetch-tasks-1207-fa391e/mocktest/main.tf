provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# All query inputs of tencentcloud_teo_prefetch_tasks_1207 are Optional, so an
# empty block must be accepted (schema level check, covered by a plan run).
data "tencentcloud_teo_prefetch_tasks_1207" "minimal" {}

# Full query: time window + one advanced filter, zone_id comes from a variable
# to verify variable interpolation inside the data source block.
data "tencentcloud_teo_prefetch_tasks_1207" "full" {
  zone_id    = var.zone_id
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

# Two filter elements, one of them with several values and fuzzy = true.
data "tencentcloud_teo_prefetch_tasks_1207" "multi_filter" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "statuses"
      values = ["processing", "success"]
      fuzzy  = false
    },
    {
      name   = "target"
      values = ["http://www.example.com/1.txt"]
      fuzzy  = true
    }
  ]
}

# Derived values over the computed tasks list, used to verify that references
# to the nested computed attribute resolve.
output "full_task_ids" {
  description = "Task ids returned by the filtered query."
  value       = [for task in data.tencentcloud_teo_prefetch_tasks_1207.full.tasks : task.job_id]
}

output "minimal_task_count" {
  description = "Number of tasks returned by the unfiltered query."
  value       = length(data.tencentcloud_teo_prefetch_tasks_1207.minimal.tasks)
}
