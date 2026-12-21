provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Unfiltered training task list of the default TI workspace: DescribeTrainingTasks
# is called with no filter and no sort option. The data source is read-only — it
# creates nothing on the cloud, so `terraform test` leaves no residue.
data "tencentcloud_tione_training_tasks" "all" {}

# Sorted and filtered view of the training task list: only tasks whose status
# equals var.task_status_filter (documented `Status` filter, e.g. SUCCEED),
# sorted by CreateTime descending. The filter / sort inputs are echoed into
# state unchanged and the cloud must return a consistent filtered view.
data "tencentcloud_tione_training_tasks" "filtered" {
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
