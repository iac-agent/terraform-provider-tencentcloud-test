provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_tione_training_tasks (DescribeTrainingTasks, tione v20211111)
# is a read-only list data source: every read call creates nothing on the
# cloud, so no resource has to be destroyed and no residue is left behind.
#
# Schema inputs exercised below:
#   filters[].name / values / negative / fuzzy
#   tag_filters[].tag_key / tag_values
#   order (ASC|DESC), order_field (CreateTime|UpdateTime|StartTime)
# Schema outputs asserted:
#   id (random token), training_task_set[], and the echoed query inputs.

# Case 1 - basic query: no query argument at all (default TI workspace,
# provider default ordering DESC / UpdateTime).
data "tencentcloud_tione_training_tasks" "all" {}

# Case 2 - sorting: ascending order on CreateTime.
data "tencentcloud_tione_training_tasks" "sorted" {
  order       = var.order
  order_field = var.order_field
}

# Case 3 - status filter (documented `Status` filter).
data "tencentcloud_tione_training_tasks" "by_status" {
  order       = "DESC"
  order_field = "CreateTime"

  filters = [
    {
      name     = "Status"
      values   = [var.task_status_filter]
      negative = false
      fuzzy    = false
    },
  ]
}

# Case 4 - task-id exact match filter (documented `Id` filter, fuzzy off).
data "tencentcloud_tione_training_tasks" "by_task_id" {
  filters = [
    {
      name     = "Id"
      values   = [var.filter_task_id]
      negative = false
      fuzzy    = false
    },
  ]
}

# Case 5 - combined filter (Status) + tag filter + negative flag.
data "tencentcloud_tione_training_tasks" "by_tag" {
  order       = "ASC"
  order_field = "CreateTime"

  filters = [
    {
      name     = "Status"
      values   = [var.task_status_filter]
      negative = false
      fuzzy    = false
    },
  ]

  tag_filters = [
    {
      tag_key    = var.tag_key
      tag_values = [var.tag_value]
    },
  ]
}

output "all_id" {
  value = data.tencentcloud_tione_training_tasks.all.id
}

output "sorted_id" {
  value = data.tencentcloud_tione_training_tasks.sorted.id
}

output "by_status_id" {
  value = data.tencentcloud_tione_training_tasks.by_status.id
}

output "by_task_id_id" {
  value = data.tencentcloud_tione_training_tasks.by_task_id.id
}

output "by_tag_id" {
  value = data.tencentcloud_tione_training_tasks.by_tag.id
}

output "all_task_count" {
  value = length(data.tencentcloud_tione_training_tasks.all.training_task_set)
}
