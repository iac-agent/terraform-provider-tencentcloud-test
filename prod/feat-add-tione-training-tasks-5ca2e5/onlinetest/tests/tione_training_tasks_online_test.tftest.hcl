# Online tests for the tencentcloud_tione_training_tasks data source
# (DescribeTrainingTasks, tione v20211111).
#
# The data source is read-only: every read only calls DescribeTrainingTasks and
# creates nothing on the cloud, so these tests leave no residue and need no
# destroy. No override_data / mock values are used: every run applies the data
# blocks against the real cloud API and asserts the real response.
#
# Every run block applies the whole main.tf configuration, so each run triggers
# one DescribeTrainingTasks call per data block (5 calls per run), listed in
# `calls` below.

# ---------------------------------------------------------------------------
# Case 1 - basic query: no filter, no sort option.
# ---------------------------------------------------------------------------
run "query_all_training_tasks" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.id != null && data.tencentcloud_tione_training_tasks.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_training_tasks.all.id}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.ti_project_id == null
    error_message = "ti_project_id was not configured and should stay null in state, got: ${data.tencentcloud_tione_training_tasks.all.ti_project_id}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.order == null && data.tencentcloud_tione_training_tasks.all.order_field == null
    error_message = "order / order_field were not configured and should stay null in state"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.filters == null && data.tencentcloud_tione_training_tasks.all.tag_filters == null
    error_message = "filters / tag_filters were not configured and should stay null in state"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.training_task_set != null
    error_message = "training_task_set should be a list (empty when the account has no training task), got null"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.id != null && task.id != "" && task.name != null && task.name != ""
    ])
    error_message = "every returned training task should carry a non-empty id and name, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : { id = task.id, name = task.name }])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.status != null && contains(["SUBMITTING", "PENDING", "STARTING", "RUNNING", "STOPPING", "STOPPED", "FAILED", "SUCCEED", "SUBMIT_FAILED"], task.status)
    ])
    error_message = "every returned training task status should be one of the documented enum values, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : task.status])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.charge_type != null && contains(["PREPAID", "POSTPAID_BY_HOUR"], task.charge_type)
    ])
    error_message = "every returned training task charge_type should be PREPAID or POSTPAID_BY_HOUR, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : task.charge_type])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.create_time != null && task.create_time != "" && task.update_time != null && task.update_time != ""
    ])
    error_message = "every returned training task should carry non-empty create_time and update_time"
  }

  # nested computed shapes are mapped correctly (or null when the API omits them)
  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.resource_config_infos == null || alltrue([
        for rc in task.resource_config_infos : can(rc.role) && can(rc.cpu) && can(rc.memory)
      ])
    ])
    error_message = "resource_config_infos should be a list of objects with role / cpu / memory"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.output == null || (can(task.output.bucket) && can(task.output.region) && can(task.output.paths))
    ])
    error_message = "output should expose bucket / region / paths (or be null)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.image_info == null || (can(task.image_info.image_type) && can(task.image_info.image_url))
    ])
    error_message = "image_info should expose image_type / image_url (or be null)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.tags == null || alltrue([for tag in task.tags : can(tag.tag_key) && can(tag.tag_value)])
    ])
    error_message = "tags should be a list of {tag_key, tag_value} (or be null)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.envs == null || alltrue([for env in task.envs : can(env.name) && can(env.value)])
    ])
    error_message = "envs should be a list of {name, value} (or be null)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.latest_operator_info == null || (can(task.latest_operator_info.sub_uin) && can(task.latest_operator_info.operation_type))
    ])
    error_message = "latest_operator_info should expose sub_uin / operation_type (or be null)"
  }
}

# ---------------------------------------------------------------------------
# Case 2 - sorting: order=ASC, order_field=CreateTime.
# ---------------------------------------------------------------------------
run "query_sorted_training_tasks" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.sorted.id != null && data.tencentcloud_tione_training_tasks.sorted.id != ""
    error_message = "the sorted data source id should be a non-empty random token, got: ${data.tencentcloud_tione_training_tasks.sorted.id}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.sorted.order == var.order && data.tencentcloud_tione_training_tasks.sorted.order_field == var.order_field
    error_message = "order / order_field should echo the configured values ${var.order} / ${var.order_field}, got: ${data.tencentcloud_tione_training_tasks.sorted.order} / ${data.tencentcloud_tione_training_tasks.sorted.order_field}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.sorted.training_task_set != null
    error_message = "the sorted view should return a list of training tasks (empty is acceptable)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.sorted.training_task_set :
      task.id != null && task.id != "" && task.create_time != null && task.create_time != ""
    ])
    error_message = "every task of the sorted view should carry a non-empty id and create_time"
  }
}

# ---------------------------------------------------------------------------
# Case 3 - filter by Status.
# ---------------------------------------------------------------------------
run "query_training_tasks_by_status" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_status.id != null && data.tencentcloud_tione_training_tasks.by_status.id != ""
    error_message = "the status-filtered data source id should be a non-empty random token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.by_status.filters) == 1 && data.tencentcloud_tione_training_tasks.by_status.filters[0].name == "Status"
    error_message = "filters[0].name should keep the configured value Status, got: ${jsonencode(data.tencentcloud_tione_training_tasks.by_status.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_status.filters[0].values == tolist([var.task_status_filter])
    error_message = "filters[0].values should keep the configured value ${jsonencode([var.task_status_filter])}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_status.filters[0].negative == false && data.tencentcloud_tione_training_tasks.by_status.filters[0].fuzzy == false
    error_message = "filters[0].negative / fuzzy should keep the configured false flags"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.by_status.training_task_set :
      task.status == var.task_status_filter
    ])
    error_message = "every returned task of the status-filtered view should have status ${var.task_status_filter}, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.by_status.training_task_set : task.status])}"
  }
}

# ---------------------------------------------------------------------------
# Case 4 - filter by Id (exact match, fuzzy off).
# ---------------------------------------------------------------------------
run "query_training_tasks_by_id" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_task_id.id != null && data.tencentcloud_tione_training_tasks.by_task_id.id != ""
    error_message = "the id-filtered data source id should be a non-empty random token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.by_task_id.filters) == 1 && data.tencentcloud_tione_training_tasks.by_task_id.filters[0].name == "Id"
    error_message = "filters[0].name should keep the configured value Id, got: ${jsonencode(data.tencentcloud_tione_training_tasks.by_task_id.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_task_id.filters[0].values == tolist([var.filter_task_id])
    error_message = "filters[0].values should keep the configured task id ${var.filter_task_id}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_task_id.filters[0].fuzzy == false
    error_message = "filters[0].fuzzy should keep the configured false flag"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.by_task_id.training_task_set :
      task.id == var.filter_task_id
    ])
    error_message = "every returned task of the id-filtered view should match the configured id ${var.filter_task_id}, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.by_task_id.training_task_set : task.id])}"
  }
}

# ---------------------------------------------------------------------------
# Case 5 - combined filter (Status) + tag filter.
# ---------------------------------------------------------------------------
run "query_training_tasks_by_tag" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_tag.id != null && data.tencentcloud_tione_training_tasks.by_tag.id != ""
    error_message = "the tag-filtered data source id should be a non-empty random token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.by_tag.tag_filters) == 1 && data.tencentcloud_tione_training_tasks.by_tag.tag_filters[0].tag_key == var.tag_key
    error_message = "tag_filters[0].tag_key should keep the configured value ${var.tag_key}, got: ${jsonencode(data.tencentcloud_tione_training_tasks.by_tag.tag_filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_tag.tag_filters[0].tag_values == tolist([var.tag_value])
    error_message = "tag_filters[0].tag_values should keep the configured value ${var.tag_value}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_tag.order == "ASC" && data.tencentcloud_tione_training_tasks.by_tag.order_field == "CreateTime"
    error_message = "order / order_field should echo the configured ASC / CreateTime"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.by_tag.training_task_set :
      task.status == var.task_status_filter
    ])
    error_message = "every returned task of the tag-filtered view should still satisfy the Status filter ${var.task_status_filter}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.by_tag.training_task_set :
      task.tags == null || alltrue([for tag in task.tags : can(tag.tag_key) && can(tag.tag_value)])
    ])
    error_message = "every returned task of the tag-filtered view should expose a well-formed tags list"
  }
}
