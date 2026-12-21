provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_training_tasks
# (DescribeTrainingTasks, TI-ONE v2021-11-11, read-only list query).
#
# Authoritative shape (IACP interface tree + provider schema):
#   ti_project_id      string        Optional  -> TiProjectId
#   filters            list(object)  Optional  -> Filters
#     element: name (string Optional), values (list(string) Optional),
#              negative (bool Optional), fuzzy (bool Optional)
#   tag_filters        list(object)  Optional  -> TagFilters
#     element: tag_key (string Optional), tag_values (list(string) Optional)
#   order              string        Optional  -> Order (ASC|DESC)
#   order_field        string        Optional  -> OrderField
#                                              (CreateTime|UpdateTime|StartTime)
#   id                 string        Computed  (random token, fwHelper.BuildToken())
#   training_task_set  list(object)  Computed  -> TrainingTaskSet
#
# APIVersion Offset / Limit are paged internally by the provider service and
# are NOT schema attributes, so they are never referenced here.
# All configurable arguments are Optional, so there is no Required argument
# and no "Missing required argument" negative case to build.
# ---------------------------------------------------------------------------

# No query argument at all: default workspace, full listing defaults.
data "tencentcloud_tione_training_tasks" "all" {}

# Filtered query exercising every Optional argument type.
data "tencentcloud_tione_training_tasks" "filtered" {
  ti_project_id = var.ti_project_id
  order         = "DESC"
  order_field   = "UpdateTime"

  filters = [
    {
      name     = "Status"
      values   = ["RUNNING", "SUCCEED"]
      negative = false
      fuzzy    = false
    },
    {
      name   = "Id"
      values = [var.filter_task_id]
    },
  ]

  tag_filters = [
    {
      tag_key    = var.tag_key
      tag_values = [var.tag_value]
    },
  ]
}

# Ascending order on a different sort field, ti_project_id only.
data "tencentcloud_tione_training_tasks" "by_project" {
  ti_project_id = var.ti_project_id
  order         = "ASC"
  order_field   = "CreateTime"
}

output "all_id" {
  description = "Random-token id of the unfiltered data source."
  value       = data.tencentcloud_tione_training_tasks.all.id
}

output "filtered_id" {
  description = "Random-token id of the filtered data source."
  value       = data.tencentcloud_tione_training_tasks.filtered.id
}

output "by_project_id" {
  description = "Random-token id of the project-scoped data source."
  value       = data.tencentcloud_tione_training_tasks.by_project.id
}

output "task_ids" {
  description = "Projection over training_task_set[].id."
  value       = [for t in data.tencentcloud_tione_training_tasks.all.training_task_set : t.id]
}

output "task_statuses" {
  description = "Projection over training_task_set[].status / name."
  value = [
    for t in data.tencentcloud_tione_training_tasks.all.training_task_set : {
      name   = t.name
      status = t.status
    }
  ]
}

output "task_leaf_attributes" {
  description = "Projection over the scalar leaf attributes of every training task."
  value = [
    for t in data.tencentcloud_tione_training_tasks.all.training_task_set : {
      framework_name    = t.framework_name
      framework_version = t.framework_version
      charge_type       = t.charge_type
      charge_status     = t.charge_status
      resource_group_id = t.resource_group_id
      training_mode     = t.training_mode
      runtime_seconds   = t.runtime_in_seconds
      create_time       = t.create_time
      start_time        = t.start_time
      end_time          = t.end_time
      failure_reason    = t.failure_reason
      update_time       = t.update_time
      billing_info      = t.billing_info
      callback_url      = t.callback_url
      sub_uin           = t.sub_uin
      sub_uin_name      = t.sub_uin_name
      app_id            = t.app_id
    }
  ]
}

output "task_nested_attributes" {
  description = "Projection over the nested object / list attributes of every training task."
  value = [
    for t in data.tencentcloud_tione_training_tasks.all.training_task_set : {
      output         = t.output.bucket
      output_paths   = t.output.paths
      image_type     = t.image_info.image_type
      image_secret   = t.image_info.image_secret.username
      tags           = [for tg in t.tags : "${tg.tag_key}=${tg.tag_value}"]
      envs           = [for e in t.envs : e.name]
      operator_info  = t.latest_operator_info.operation_type
      resource_roles = [for rc in t.resource_config_infos : rc.role]
      rdma_enable    = [for rc in t.resource_config_infos : rc.rdma_config.enable]
    }
  ]
}
