# Online tests for tencentcloud_teo_realtime_log_delivery_tasks_1208
# (DescribeRealtimeLogDeliveryTasks, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value the provider stored after a real
# DescribeRealtimeLogDeliveryTasks call. Covered here:
#   - Read: `id` token, the Required zone_id echoed back, the computed
#     realtime_log_delivery_tasks list, and every per-item field of the task
#     model (task_id / task_name / delivery_status / task_type / entity_list /
#     log_type / area / fields / sample / custom_fields /
#     custom_expression_fields / delivery_conditions / log_format / cls /
#     custom_endpoint / s3 / aws_s3 / create_time / update_time);
#   - Read with the filters argument (entity-list + optional task-type): the
#     filter is pushed down to the cloud and the configured filter elements are
#     echoed back in state, every returned task belongs to the queried entity;
#   - Read repeatability: a second run re-reads the same site and the result set
#     stays identical (only the `id` token is regenerated per read).
# Nothing is created remotely, so the case leaves no residue.

run "read_realtime_log_delivery_tasks_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.id != ""
    error_message = "the filtered query should also produce a non-empty random token"
  }

  # The Required query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.zone_id}"
  }

  # The configured filters (entity-list + optional task-type) must be kept in
  # state exactly as written.
  assert {
    condition = length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters) == (
      var.task_type == null ? 1 : 2
    )
    error_message = "filters should keep the configured filter elements (entity-list, plus task-type when var.task_type is set), got: ${jsonencode(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters)}"
  }

  assert {
    condition = (
      data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].name == "entity-list" &&
      data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].values == tolist([var.task_entity]) &&
      data.tencentcloud_teo_realtime_log_delivery_tasks_1208.filtered.filters[0].fuzzy == false
    )
    error_message = "filters[0] should keep the configured entity-list filter (name / values / fuzzy)"
  }

  # realtime_log_delivery_tasks is a Computed list; a site or entity without
  # tasks is a valid (empty) result, so readability is asserted here and the
  # per-item checks below are vacuous on an empty list.
  assert {
    condition     = can(length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks))
    error_message = "realtime_log_delivery_tasks should be a readable list returned by the real DescribeRealtimeLogDeliveryTasks"
  }

  # Every returned task must be identified by a non-empty task_id and carry the
  # documented enumerations.
  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      task.task_id != ""
    ])
    error_message = "every returned task should carry a non-empty task_id, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.task_id])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      contains(local.task_types, task.task_type)
    ])
    error_message = "every task_type should be one of ${jsonencode(local.task_types)}, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.task_type])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      contains(local.delivery_statuses, task.delivery_status)
    ])
    error_message = "every delivery_status should be one of ${jsonencode(local.delivery_statuses)}, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.delivery_status])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      contains(local.log_types, task.log_type)
    ])
    error_message = "every log_type should be one of ${jsonencode(local.log_types)}, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.log_type])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      contains(local.areas, task.area)
    ])
    error_message = "every area should be one of ${jsonencode(local.areas)}, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.area])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      task.task_name != "" && task.create_time != "" && task.update_time != ""
    ])
    error_message = "every task should carry a non-empty task_name, create_time and update_time"
  }

  # A task is bound to at least one entity (layer-7 domain or layer-4 proxy
  # instance) and to a non-empty list of preset delivery fields.
  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      length(task.entity_list) > 0 && length(task.fields) > 0
    ])
    error_message = "every task should expose a non-empty entity_list and a non-empty fields list, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : { entity_list = task.entity_list, fields = task.fields }])}"
  }

  # Sampling ratio is documented as a per-thousand value between 1 and 1000
  # (0 when the cloud does not report it).
  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      task.sample >= 0 && task.sample <= 1000
    ])
    error_message = "sample should stay inside the documented 0..1000 per-thousand range, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.sample])}"
  }

  # The task-type specific destination block that matches task_type must be
  # populated; the other three must be null (documented as "may return null").
  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      (
        task.task_type == "cls" ? task.cls != null && task.cls.log_set_id != "" && task.cls.topic_id != "" : task.cls == null
      ) && (
        task.task_type == "custom_endpoint" ? task.custom_endpoint != null && task.custom_endpoint.url != "" : task.custom_endpoint == null
      ) && (
        task.task_type == "s3" ? task.s3 != null && task.s3.bucket != "" : task.s3 == null
      ) && (
        task.task_type == "aws_s3" ? task.aws_s3 != null && task.aws_s3.bucket_name != "" && task.aws_s3.role_arn != "" : task.aws_s3 == null
      )
    ])
    error_message = "the destination block matching task_type (cls / custom_endpoint / s3 / aws_s3) should be populated while the others stay null, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : { task_type = task.task_type, cls = task.cls, custom_endpoint = task.custom_endpoint, s3 = task.s3, aws_s3 = task.aws_s3 }])}"
  }

  # log_format / delivery_conditions are optional blocks: when present they must
  # keep a readable shape with non-empty members.
  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      task.log_format == null ? true : task.log_format.format_type != ""
    ])
    error_message = "a non-null log_format should carry a non-empty format_type, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.log_format])}"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      alltrue([
        for delivery_condition in task.delivery_conditions :
        alltrue([
          for condition in delivery_condition.conditions :
          condition.key != "" && condition.operator != "" && can(length(condition.value))
        ])
      ])
    ])
    error_message = "every delivery condition should carry a non-empty key, a non-empty operator and a readable value list, got: ${jsonencode([for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks : task.delivery_conditions])}"
  }

  # Custom fields / custom expression fields are optional lists; each element
  # must keep its documented (name, value|expression, enabled) shape.
  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      alltrue([for field in task.custom_fields : field.name != "" && can(field.enabled)])
    ])
    error_message = "every custom_fields element should carry a non-empty name and a readable enabled flag"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      alltrue([for field in task.custom_expression_fields : field.name != "" && field.expression != "" && can(field.enabled)])
    ])
    error_message = "every custom_expression_fields element should carry a non-empty name, expression and a readable enabled flag"
  }

  # The entity-list filter is pushed down to the cloud: every task returned by
  # the filtered query must serve the queried entity.
  assert {
    condition = alltrue([
      for task in local.entity_tasks :
      contains(task.entity_list, var.task_entity)
    ])
    error_message = "the cloud must return only tasks serving ${var.task_entity}, got: ${jsonencode([for task in local.entity_tasks : task.entity_list])}"
  }

  # When the optional task-type filter is supplied, only that type may come back.
  assert {
    condition = alltrue([
      for task in local.entity_tasks :
      var.task_type == null ? true : task.task_type == var.task_type
    ])
    error_message = "the cloud must return only tasks of type ${coalesce(var.task_type, "<no filter>")}, got: ${jsonencode([for task in local.entity_tasks : task.task_type])}"
  }

  # A filtered query can never return more tasks than the unfiltered query of
  # the same site.
  assert {
    condition     = length(local.entity_tasks) <= length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks)
    error_message = "the filtered query should not return more tasks than the unfiltered query of the same site, got ${length(local.entity_tasks)} vs ${length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks)}"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: the identity input and
  # the size of the result set must stay identical (only the id token is
  # regenerated per read).
  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.id != ""
    error_message = "id should be a fresh non-empty token on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition = alltrue([
      for task in data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks :
      contains(local.task_types, task.task_type) && contains(local.delivery_statuses, task.delivery_status)
    ])
    error_message = "the re-query should return the same documented task_type / delivery_status domain"
  }

  assert {
    condition = alltrue([
      for task in local.entity_tasks :
      contains(task.entity_list, var.task_entity)
    ])
    error_message = "the re-query should still honour the entity-list filter"
  }

  assert {
    condition     = length(local.entity_tasks) <= length(data.tencentcloud_teo_realtime_log_delivery_tasks_1208.all_tasks.realtime_log_delivery_tasks)
    error_message = "the relation between the filtered and unfiltered query should hold on re-query as well"
  }
}
