provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_realtime_log_delivery_tasks_1208
# (teo v2022-09-01, framework stack, data source only: the single Read calls
# DescribeRealtimeLogDeliveryTasks with ZoneId / Filters and maps the returned
# task list into state; the provider pages internally with Offset / Limit and
# `id` is a random token generated at read time).
#
# The data source is read-only, so nothing is created remotely: it only queries
# the realtime log delivery tasks of an existing EdgeOne site (zone_id) owned by
# the execution credentials. The site and its tasks are never modified, deletion
# protection is not involved and `terraform test` has nothing to destroy, so the
# case leaves no residue behind.
# ==============================================================================

# Unfiltered query: only the Required zone_id is set, i.e. "return every
# realtime log delivery task of this site".
data "tencentcloud_teo_realtime_log_delivery_tasks_1208" "all_tasks" {
  zone_id = var.zone_id
}

# Filtered query: entity-list filter, non-fuzzy, on an entity that is expected
# to own realtime log delivery tasks. Optional task_type narrows it further via
# the task-type filter (a second filter element, so the nested list(object)
# argument is exercised with more than one element).
data "tencentcloud_teo_realtime_log_delivery_tasks_1208" "filtered" {
  zone_id = var.zone_id

  filters = concat(
    [
      {
        name   = "entity-list"
        values = [var.task_entity]
        fuzzy  = false
      }
    ],
    var.task_type == null ? [] : [
      {
        name   = "task-type"
        values = [var.task_type]
        fuzzy  = false
      }
    ],
  )
}

locals {
  # Tasks of the queried entity, projected from the filtered query.
  entity_tasks = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.realtime_log_delivery_tasks

  # Documented enumerations, used to prove the cloud really returned a value of
  # the documented domain instead of an arbitrary string.
  delivery_statuses = ["enabled", "disabled", "deleted"]
  task_types        = ["cls", "custom_endpoint", "s3", "aws_s3", "log_analysis"]
  log_types = [
    "l7-access-logs", "application", "function", "web-attack", "domain",
    "web-rateLiming", "web-rule", "web-bot",
  ]
  areas = ["mainland", "overseas"]
}
