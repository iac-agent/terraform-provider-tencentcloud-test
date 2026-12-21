# Mock tests for the tencentcloud_tione_training_tasks data source
# (DescribeTrainingTasks, TI-ONE v2021-11-11, read-only list query).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * every configurable argument is Optional:
#       ti_project_id  string        -> TiProjectId
#       filters        list(object)  -> Filters  { name, values, negative, fuzzy }
#       tag_filters    list(object)  -> TagFilters { tag_key, tag_values }
#       order          string        -> Order (ASC | DESC)
#       order_field    string        -> OrderField (CreateTime | UpdateTime | StartTime)
#   * APIVersion Offset / Limit are paged internally by the provider service
#     and are NOT schema attributes, so they are never referenced here.
#   * computed `id`                - random token (JSON resource_id = fwHelper.BuildToken())
#   * computed `training_task_set` - list of objects with 29 attributes
#     (id, name, framework_name, framework_version, framework_environment,
#      charge_type, charge_status, resource_group_id, resource_config_infos,
#      training_mode, status, runtime_in_seconds, create_time, start_time,
#      end_time, output, failure_reason, update_time, billing_info,
#      resource_group_name, image_info, message, tags, callback_url, sub_uin,
#      sub_uin_name, app_id, envs, latest_operator_info).
#
# Mock mode never executes the provider Read (override_data replaces the whole
# data source result); the value of these runs is the part Terraform checks
# against the provider schema:
#   * every configuration shape (empty, filtered, project-scoped) is accepted
#     at plan (no Unsupported argument / Value Conversion Error for the
#     list(object) filters / tag_filters or the string order arguments);
#   * all arguments are Optional, so an empty configuration plans;
#   * references to every leaf / nested attribute of the computed nested object
#     type-check and resolve through outputs.
#
# Terraform 1.11 cannot build a "list of object" value for a framework
# ListNestedAttribute inside override_data (it yields a tuple and fails with
# "expected object type, found tuple"), so training_task_set is not mocked and
# Terraform synthesizes an empty list; the per-element mapping into state is
# covered by the provider's Go unit tests
# (tencentcloud/services/tione/data_source_tc_tione_training_tasks_test.go).

override_data {
  target = data.tencentcloud_tione_training_tasks.all
  values = {
    id = "mock-tione-tasks-token-all-5ca2e5"
  }
}

override_data {
  target = data.tencentcloud_tione_training_tasks.filtered
  values = {
    id = "mock-tione-tasks-token-filtered-5ca2e5"
  }
}

override_data {
  target = data.tencentcloud_tione_training_tasks.by_project
  values = {
    id = "mock-tione-tasks-token-project-5ca2e5"
  }
}

# Schema check: every argument is Optional, so an empty configuration must
# plan and the computed nested list must plan as a non-null empty list.
run "plan_without_arguments" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.id != null
    error_message = "the data source must be planable without any query argument"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.training_task_set != null && length(data.tencentcloud_tione_training_tasks.all.training_task_set) == 0
    error_message = "the computed training_task_set list should plan to a non-null (empty) list"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.ti_project_id == null && data.tencentcloud_tione_training_tasks.all.order == null && data.tencentcloud_tione_training_tasks.all.order_field == null
    error_message = "omitted Optional arguments must stay null instead of being defaulted by the schema"
  }
}

# Schema check: filters and tag_filters are list(object) with Optional element
# attributes; the full filtered configuration is accepted at plan.
run "plan_filtered_query" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.filtered.filters) == 2 && data.tencentcloud_tione_training_tasks.filtered.filters[0].name == "Status"
    error_message = "filters must accept a list(object) element with name / values / negative / fuzzy"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.filtered.filters[0].values) == 2 && data.tencentcloud_tione_training_tasks.filtered.filters[1].values[0] == var.filter_task_id
    error_message = "filters[].values must resolve as a list(string), including interpolated values"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.filters[1].negative == null && data.tencentcloud_tione_training_tasks.filtered.filters[1].fuzzy == null
    error_message = "omitted Optional negative / fuzzy flags inside a filter element must stay null"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.filtered.tag_filters) == 1 && data.tencentcloud_tione_training_tasks.filtered.tag_filters[0].tag_key == var.tag_key && data.tencentcloud_tione_training_tasks.filtered.tag_filters[0].tag_values[0] == var.tag_value
    error_message = "tag_filters must accept a list(object) element with tag_key / tag_values"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.ti_project_id == var.ti_project_id && data.tencentcloud_tione_training_tasks.filtered.order == "DESC" && data.tencentcloud_tione_training_tasks.filtered.order_field == "UpdateTime"
    error_message = "ti_project_id / order / order_field must be accepted as string query inputs"
  }
}

# Schema check: project-scoped query with the other documented enum values.
run "plan_project_scoped_query" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_project.ti_project_id == var.ti_project_id && data.tencentcloud_tione_training_tasks.by_project.order == "ASC" && data.tencentcloud_tione_training_tasks.by_project.order_field == "CreateTime"
    error_message = "ASC order on CreateTime must be accepted with ti_project_id"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.by_project.filters == null && data.tencentcloud_tione_training_tasks.by_project.tag_filters == null
    error_message = "omitted filters / tag_filters must stay null"
  }
}

# apply + override: every configuration is accepted end to end and each
# instance keeps its own mocked random-token id, exposed through outputs.
run "apply_read_data_sources" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_training_tasks.all.id == "mock-tione-tasks-token-all-5ca2e5" && output.all_id == "mock-tione-tasks-token-all-5ca2e5"
    error_message = "the unfiltered data source id should reach state and outputs"
  }

  assert {
    condition     = data.tencentcloud_tione_training_tasks.filtered.id == "mock-tione-tasks-token-filtered-5ca2e5" && data.tencentcloud_tione_training_tasks.by_project.id == "mock-tione-tasks-token-project-5ca2e5" && data.tencentcloud_tione_training_tasks.all.id != data.tencentcloud_tione_training_tasks.filtered.id
    error_message = "each data source instance should carry its own id token"
  }
}

# Leaf / nested attribute references: every attribute of the computed nested
# object type must exist, otherwise the for-expressions in main.tf fail to
# type-check; the unmocked list resolves to an empty list.
run "apply_element_attribute_references" {
  command = apply

  assert {
    condition     = length(output.task_ids) == length(data.tencentcloud_tione_training_tasks.all.training_task_set) && length(output.task_leaf_attributes) == length(data.tencentcloud_tione_training_tasks.all.training_task_set) && length(output.task_nested_attributes) == length(data.tencentcloud_tione_training_tasks.all.training_task_set)
    error_message = "all scalar and nested training_task_set attributes must be referenceable on every element"
  }

  assert {
    condition     = length(data.tencentcloud_tione_training_tasks.all.training_task_set) == 0
    error_message = "the unmocked training_task_set must resolve to an empty list, not break resolution"
  }
}
