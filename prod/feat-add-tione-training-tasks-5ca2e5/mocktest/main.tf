provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the TI-ONE training task list (DescribeTrainingTasks, tione v20211111).
# All request parameters (ti_project_id / filters / tag_filters / order /
# order_field) are Optional, so a data block with no arguments is valid.

data "tencentcloud_tione_training_tasks" "all" {}

data "tencentcloud_tione_training_tasks" "filtered" {
  ti_project_id = "tf-test-ti-project"
  order         = "ASC"
  order_field   = "CreateTime"

  filters = [
    {
      name     = "Status"
      values   = ["RUNNING"]
      negative = false
      fuzzy    = false
    }
  ]

  tag_filters = [
    {
      tag_key    = "env"
      tag_values = ["test"]
    }
  ]
}
