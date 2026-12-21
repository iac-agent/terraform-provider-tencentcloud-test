# Online tests for the tencentcloud_tione_training_tasks data source
# (DescribeTrainingTasks, tione v20211111).
#
# The data source is read-only: it only calls DescribeTrainingTasks and creates
# no cloud resources, so these tests produce no residue and need no destroy.
# No override_data / mock values are used: every run applies the data blocks
# against the real cloud API and asserts the real DescribeTrainingTasks response.
#   run 1: unfiltered query (Read path) — id token non-empty, echo of the unset
#          optional inputs, well-formed training_task_set returned by the cloud;
#   run 2: filtered + sorted query — the configured order / order_field /
#          filters are echoed into state unchanged and every returned task
#          matches the Status filter.

run "query_all_training_tasks" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.id != null && data.tencentcloud_tione_training_tasks.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_training_tasks.all.id}"
  }

  # --- the optional query inputs left unset stay null in state ---
  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.ti_project_id == null
    error_message = "ti_project_id was not configured and should stay null in state, got: ${data.tencentcloud_tione_training_tasks.all.ti_project_id}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.order == null && data.tencentcloud_tione_training_tasks.all.order_field == null
    error_message = "order / order_field were not configured and should stay null in state, got order=${data.tencentcloud_tione_training_tasks.all.order} order_field=${data.tencentcloud_tione_training_tasks.all.order_field}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.filters == null && data.tencentcloud_tione_training_tasks.all.tag_filters == null
    error_message = "filters / tag_filters were not configured and should stay null in state"
  }

  # --- training_task_set is always a well-formed list (may legitimately be empty) ---
  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.training_task_set != null
    error_message = "training_task_set should be a list (empty when the account has no training task), got null"
  }

  # --- every returned task carries the key identity attributes ---
  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.id != null && task.id != ""
    ])
    error_message = "every returned training task should carry a non-empty id, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : task.id])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.name != null && task.name != ""
    ])
    error_message = "every returned training task should carry a non-empty name, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : task.name])}"
  }

  # --- the computed status / charge_type fields are read back from the cloud ---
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

  # --- timestamps returned by the cloud ---
  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.create_time != null && task.create_time != ""
    ])
    error_message = "every returned training task should carry a non-empty create_time, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : task.create_time])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.update_time != null && task.update_time != ""
    ])
    error_message = "every returned training task should carry a non-empty update_time, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.all.training_task_set : task.update_time])}"
  }

  # --- nested computed objects / lists are mapped with the right shapes ---
  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.resource_config_infos == null || (can(task.resource_config_infos) && alltrue([
        for rc in task.resource_config_infos : can(rc.role) && can(rc.cpu) && can(rc.memory)
      ]))
    ])
    error_message = "every returned training task should expose resource_config_infos as a list of objects with role / cpu / memory (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.output == null || (can(task.output.bucket) && can(task.output.region) && can(task.output.paths))
    ])
    error_message = "every returned training task should expose an output object with bucket / region / paths (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.image_info == null || (can(task.image_info.image_type) && can(task.image_info.image_url))
    ])
    error_message = "every returned training task should expose an image_info object with image_type / image_url (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.tags == null || (can(task.tags) && alltrue([
        for tag in task.tags : can(tag.tag_key) && can(tag.tag_value)
      ]))
    ])
    error_message = "every returned training task should expose tags as a list of {tag_key, tag_value} objects (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.envs == null || (can(task.envs) && alltrue([
        for env in task.envs : can(env.name) && can(env.value)
      ]))
    ])
    error_message = "every returned training task should expose envs as a list of {name, value} objects (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.all.training_task_set :
      task.latest_operator_info == null || (can(task.latest_operator_info.sub_uin) && can(task.latest_operator_info.operation_type))
    ])
    error_message = "every returned training task should expose a latest_operator_info object with sub_uin / operation_type (or null when the API omits it)"
  }
}

run "query_filtered_training_tasks" {
  command = apply

  # --- identity of the filtered data source read ---
  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.id != null && data.tencentcloud_tione_training_tasks.filtered.id != ""
    error_message = "the filtered data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_training_tasks.filtered.id}"
  }

  # --- the configured sort options are echoed into state unchanged ---
  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.order == "DESC"
    error_message = "order should keep the configured value DESC, got: ${data.tencentcloud_tione_training_tasks.filtered.order}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.order_field == "CreateTime"
    error_message = "order_field should keep the configured value CreateTime, got: ${data.tencentcloud_tione_training_tasks.filtered.order_field}"
  }

  # --- the configured filter is echoed into state unchanged ---
  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.filtered.filters) == 1 && data.tencentcloud_tione_training_tasks.filtered.filters[0].name == "Status"
    error_message = "filters[0].name should keep the configured value Status, got: ${jsonencode(data.tencentcloud_tione_training_tasks.filtered.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.filters[0].values == tolist([var.task_status_filter])
    error_message = "filters[0].values should keep the configured value ${jsonencode([var.task_status_filter])}, got: ${jsonencode(data.tencentcloud_tione_training_tasks.filtered.filters[0].values)}"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.filters[0].negative == false && data.tencentcloud_tione_training_tasks.filtered.filters[0].fuzzy == false
    error_message = "filters[0].negative / filters[0].fuzzy should keep the configured false flags"
  }

  # --- read-back consistency: every task of the filtered view matches the
  #     Status filter (empty result is legitimate when no task has that status) ---
  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.filtered.training_task_set :
      task.status == var.task_status_filter
    ])
    error_message = "every returned training task of the filtered view should have status ${var.task_status_filter}, got: ${jsonencode([for task in data.tencentcloud_tione_training_tasks.filtered.training_task_set : task.status])}"
  }

  # --- every task of the filtered view still carries a non-empty id / name ---
  assert {
    condition = alltrue([
      for task in data.tencentcloud_tione_training_tasks.filtered.training_task_set :
      task.id != null && task.id != "" && task.name != null && task.name != ""
    ])
    error_message = "every returned training task of the filtered view should carry a non-empty id and name"
  }
}
