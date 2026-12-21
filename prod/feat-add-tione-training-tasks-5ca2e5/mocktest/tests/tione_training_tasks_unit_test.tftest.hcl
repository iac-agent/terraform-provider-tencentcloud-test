# Mock tests for the tencentcloud_tione_training_tasks data source
# (DescribeTrainingTasks, tione v20211111).
#
# All request parameters (ti_project_id / filters / tag_filters / order /
# order_field) are Optional, and training_task_set is Computed. In override
# mode the provider Read is not executed, and override_data cannot build a
# list-of-object value for a framework ListNestedAttribute, so
# training_task_set stays an empty list here. Field mapping is covered by the
# provider's Go unit tests.

override_data {
  target = data.tencentcloud_tione_training_tasks.all
  values = {}
}

override_data {
  target = data.tencentcloud_tione_training_tasks.filtered
  values = {}
}

# Schema check: every request parameter is Optional, so a data block with no
# arguments must pass plan.
run "plan_minimal" {
  command = plan
}

run "query_all_training_tasks" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.all.training_task_set) == 0
    error_message = "training_task_set should be an empty list under override_data (list-of-object not mockable)"
  }
}

run "query_filtered_training_tasks" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.id != ""
    error_message = "filtered data source id should be a non-empty generated token"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.ti_project_id == "tf-test-ti-project"
    error_message = "ti_project_id should keep the configured workspace id"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.order == "ASC" && data.tencentcloud_tione_training_tasks.filtered.order_field == "CreateTime"
    error_message = "order / order_field should keep the configured sort options"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.filters[0].name == "Status" && data.tencentcloud_tione_training_tasks.filtered.filters[0].values == tolist(["RUNNING"]) && data.tencentcloud_tione_training_tasks.filtered.filters[0].negative == false && data.tencentcloud_tione_training_tasks.filtered.filters[0].fuzzy == false
    error_message = "filters should keep the configured name / values / negative / fuzzy"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.tag_filters[0].tag_key == "env" && data.tencentcloud_tione_training_tasks.filtered.tag_filters[0].tag_values == tolist(["test"])
    error_message = "tag_filters should keep the configured tag_key / tag_values"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.filtered.training_task_set) == 0
    error_message = "filtered training_task_set should be an empty list under override_data"
  }
}
