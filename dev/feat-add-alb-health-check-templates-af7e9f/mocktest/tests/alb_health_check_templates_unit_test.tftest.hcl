# Mock tests for the tencentcloud_alb_health_check_templates data source
# (DescribeHealthCheckTemplates, ALB v2025-10-30, read-only query).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * both configurable arguments are Optional:
#       filters                    list(object{ name, values })
#       health_check_template_ids  list(string)
#   * computed `id`                 - random token (JSON resource_id = fwHelper.BuildToken());
#   * computed `health_check_templates` - list of object with 16 leaf attributes
#     (create_time, health_check_codes, health_check_healthy_threshold,
#      health_check_host, health_check_http_version, health_check_interval,
#      health_check_method, health_check_path, health_check_port,
#      health_check_protocol, health_check_template_id,
#      health_check_template_name, health_check_timeout,
#      health_check_unhealthy_threshold, modify_time, tags{tag_key,tag_value}).
#
# Mock mode does not execute the provider Read (override_data replaces the whole
# data source result). What these runs really verify is the part Terraform
# checks against the provider schema:
#   * every configuration shape is accepted at plan (no Unsupported argument /
#     Value Conversion Error for filters list(object) or the id list);
#   * the only two arguments are Optional, so a fully empty configuration plans;
#   * references to all 16 leaf attributes of the computed nested object, plus
#     the nested-nested tags list, type-check and resolve through outputs.
#
# Terraform 1.11 cannot build a "list of object" value for a framework
# ListNestedAttribute inside override_data (it always yields a tuple and fails
# with "expected object type, found tuple"; function calls such as tolist() are
# also rejected in mock values), so health_check_templates is not mocked and
# Terraform synthesizes an empty list. The per-element mapping into state is
# covered by the provider's Go unit tests
# (tencentcloud/services/alb/data_source_tc_alb_health_check_templates_test.go).

override_data {
  target = data.tencentcloud_alb_health_check_templates.all
  values = {
    id = "mock-hct-token-all-af7e9f"
  }
}

override_data {
  target = data.tencentcloud_alb_health_check_templates.by_name
  values = {
    id = "mock-hct-token-by-name-af7e9f"
  }
}

override_data {
  target = data.tencentcloud_alb_health_check_templates.by_protocol_and_ids
  values = {
    id = "mock-hct-token-protocol-af7e9f"
  }
}

override_data {
  target = data.tencentcloud_alb_health_check_templates.by_ids_only
  values = {
    id = "mock-hct-token-ids-af7e9f"
  }
}

# Schema check: both query arguments are Optional, so an empty configuration
# must plan, and the computed nested list must plan as a non-null empty list.
run "plan_without_arguments" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.id != null
    error_message = "the data source must be planable without any query argument"
  }

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.health_check_templates != null && length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) == 0
    error_message = "the computed health_check_templates list should plan to a non-null (empty) list"
  }
}

# Schema check: filters is list(object{name, values}) with both element
# attributes Required; the whole object list is accepted at plan.
run "plan_filters_list_object" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_name.filters) == 1 && data.tencentcloud_alb_health_check_templates.by_name.filters[0].name == "HealthCheckTemplateName"
    error_message = "filters must accept a list(object) element with name / values"
  }

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.by_name.filters[0].values[0] == var.filter_template_name
    error_message = "filters[0].values must resolve to the interpolated variable value"
  }
}

# Schema check: health_check_template_ids is list(string) and the two query
# arguments can be combined.
run "plan_ids_and_combined" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_ids_only.health_check_template_ids) == 2 && data.tencentcloud_alb_health_check_templates.by_ids_only.health_check_template_ids[1] == "hct-mock0002"
    error_message = "health_check_template_ids must accept a list(string) query input"
  }

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.by_protocol_and_ids.filters[0].name == "HealthCheckProtocol" && length(data.tencentcloud_alb_health_check_templates.by_protocol_and_ids.health_check_template_ids) == 2
    error_message = "filters and health_check_template_ids must be accepted together"
  }
}

# apply + override: the configuration is accepted end to end and each instance
# keeps its own mocked random-token id, which is also exposed to outputs.
run "apply_read_by_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.id == "mock-hct-token-all-af7e9f" && output.all_id == "mock-hct-token-all-af7e9f"
    error_message = "the unfiltered data source id should reach state and outputs"
  }

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.by_name.id == "mock-hct-token-by-name-af7e9f" && output.by_name_id == "mock-hct-token-by-name-af7e9f" && data.tencentcloud_alb_health_check_templates.all.id != data.tencentcloud_alb_health_check_templates.by_name.id
    error_message = "each data source instance should carry its own id token"
  }
}

# Leaf attribute references: every attribute of the computed nested object
# (string / number / list(string) / nested tags list) has to exist on the
# element type, otherwise the for-expressions in main.tf fail to type-check.
run "apply_element_attribute_references" {
  command = apply

  assert {
    condition     = length(output.template_ids) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.template_names) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.template_protocols) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates)
    error_message = "health_check_template_id / _name / health_check_protocol must be referenceable on every element"
  }

  assert {
    condition     = length(output.template_numeric_params) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.template_timestamps) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates)
    error_message = "the numeric health check parameters plus create_time / modify_time / http version / method / path / host must be referenceable"
  }

  assert {
    condition     = length(output.template_codes) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.template_tag_pairs) == length(flatten([for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : [for tg in t.tags : tg.tag_key]]))
    error_message = "health_check_codes (list) and tags (nested list with tag_key / tag_value) must be referenceable"
  }
}
