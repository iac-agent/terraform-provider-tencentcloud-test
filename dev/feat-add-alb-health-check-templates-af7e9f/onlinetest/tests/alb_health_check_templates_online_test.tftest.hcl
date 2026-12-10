# Online tests for the tencentcloud_alb_health_check_templates data source
# (ALB v2025-10-30: DescribeHealthCheckTemplates, framework stack).
#
# No override_data / mock block: every assertion reads the value the provider
# stored after a real DescribeHealthCheckTemplates call.
#
# Authoritative shape (IACP interface tree + provider schema):
#   * filters                    Optional list(object{ name, values })
#   * health_check_template_ids  Optional list(string)
#   * id                         Computed — random token (fwHelper.BuildToken())
#   * health_check_templates     Computed — list(object) with 16 leaf attributes
#     (create_time, health_check_codes, health_check_healthy_threshold,
#      health_check_host, health_check_http_version, health_check_interval,
#      health_check_method, health_check_path, health_check_port,
#      health_check_protocol, health_check_template_id,
#      health_check_template_name, health_check_timeout,
#      health_check_unhealthy_threshold, modify_time, tags{tag_key,tag_value}).
#
# The data source is read-only (no Create/Update/Delete), so the lifecycle
# coverage is Read plus a second apply that re-runs Read against the real cloud
# (refresh/re-read stability). Nothing is created remotely, so `terraform test`
# teardown is a no-op and the case leaves no residue and references no existing
# cloud resource beyond the read-only query arguments the caller supplies.

# ---------------------------------------------------------------------------
# Read (case 1): full enumeration — both query arguments omitted.
# ---------------------------------------------------------------------------
run "read_all_health_check_templates" {
  command = apply

  # (1) id is non-empty: it is a random token built at read time, so a
  # non-empty value proves Read ran and persisted state.
  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.all.id) > 0
    error_message = "id (random token generated at read time) should not be empty"
  }

  # health_check_templates must be a non-null list — null would mean the field
  # was never written by Read.
  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.health_check_templates != null
    error_message = "health_check_templates should be a non-null list after Read"
  }

  # (2) read-back of the queried fields: every element returned by the real
  # cloud must expose a non-empty template id / name and a documented protocol.
  assert {
    condition = alltrue([
      for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates :
      can(regex("^hct-[0-9a-zA-Z]+$", t.health_check_template_id))
    ])
    error_message = "every health_check_template_id should be a cloud id of the form hct-xxxx, got: ${jsonencode(output.all_template_ids)}"
  }

  assert {
    condition = alltrue([
      for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates :
      length(t.health_check_template_name) > 0
    ])
    error_message = "every health_check_template_name should be non-empty, got: ${jsonencode(output.all_template_names)}"
  }

  assert {
    condition = alltrue([
      for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates :
      contains(["HTTP", "HTTPS", "TCP", "GRPC", "GRPCS"], t.health_check_protocol)
    ])
    error_message = "every health_check_protocol should be one of HTTP/HTTPS/TCP/GRPC/GRPCS, got: ${jsonencode(output.all_template_protocols)}"
  }

  # Template ids are the stable identity of a template: unique per region, and
  # the projections must cover every element of the list.
  assert {
    condition     = length(distinct(output.all_template_ids)) == length(output.all_template_ids)
    error_message = "health_check_template_id values should be unique, got: ${jsonencode(output.all_template_ids)}"
  }

  assert {
    condition     = length(output.all_template_names) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_protocols) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_numeric_params) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_codes) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_timestamps) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates)
    error_message = "the projections over health_check_templates should cover every element of the list"
  }

  # Numeric parameters must fall inside the ranges documented by the API — this
  # validates that the uint64 -> number mapping does not corrupt the values.
  assert {
    condition = alltrue([
      for p in output.all_template_numeric_params :
      p.interval >= 2 && p.interval <= 300 &&
      p.timeout >= 2 && p.timeout <= 60 &&
      p.port >= 0 && p.port <= 65535 &&
      p.healthy_threshold >= 2 && p.healthy_threshold <= 10 &&
      p.unhealthy_threshold >= 2 && p.unhealthy_threshold <= 10
    ])
    error_message = "every numeric health check parameter should be inside its documented range, got: ${jsonencode(output.all_template_numeric_params)}"
  }

  # Nested list attribute: health_check_codes must be a non-null list whose
  # elements are non-empty strings (HTTP/HTTPS: http_Nxx, GRPC/GRPCS: numbers
  # or ranges).
  assert {
    condition = alltrue([
      for codes in output.all_template_codes :
      codes != null && alltrue([for c in codes : length(c) > 0])
    ])
    error_message = "health_check_codes should be a non-null list of non-empty strings, got: ${jsonencode(output.all_template_codes)}"
  }

  # Nested-nested object: tags must flatten to non-empty "key=value" pairs.
  assert {
    condition = alltrue([
      for pair in output.all_template_tag_pairs : length(pair) > 1
    ])
    error_message = "every tag should expose a non-empty tag_key/tag_value pair, got: ${jsonencode(output.all_template_tag_pairs)}"
  }

  # create_time / modify_time are documented as returned by the API; they must
  # be non-null (may be empty strings only if the cloud omits them).
  assert {
    condition = alltrue([
      for ts in output.all_template_timestamps :
      ts.create_time != null && ts.modify_time != null
    ])
    error_message = "create_time / modify_time should not be null after Read"
  }
}

# ---------------------------------------------------------------------------
# Read (case 2): filters[].name = HealthCheckTemplateName.
# ---------------------------------------------------------------------------
run "query_by_template_name_filter" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_name.id) > 0
    error_message = "id (random token generated at read time) should not be empty for the name-filtered query"
  }

  # The name filter must actually narrow the result: every returned template
  # has to carry the requested name.
  assert {
    condition = alltrue([
      for name in output.by_name_template_names : name == var.health_check_template_name
    ])
    error_message = "every template returned by the HealthCheckTemplateName filter should be named ${var.health_check_template_name}, got: ${jsonencode(output.by_name_template_names)}"
  }

  # The filter is an exact lookup on an existing template name, so it must
  # return at least one template.
  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_name.health_check_templates) >= 1
    error_message = "the HealthCheckTemplateName filter for ${var.health_check_template_name} should return at least one template, got 0 (check the value against the templates of region ${var.region})"
  }
}

# ---------------------------------------------------------------------------
# Read (case 3): health_check_template_ids exact lookup.
# ---------------------------------------------------------------------------
run "query_by_template_ids" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_ids.id) > 0
    error_message = "id (random token generated at read time) should not be empty for the id-queried data source"
  }

  # The requested id must be part of the result set.
  assert {
    condition     = contains(output.by_ids_template_ids, var.health_check_template_id)
    error_message = "the queried health_check_template_id ${var.health_check_template_id} should appear in health_check_templates[].health_check_template_id, got: ${jsonencode(output.by_ids_template_ids)}"
  }

  # Only the requested template(s) come back, and each carries its name.
  assert {
    condition = alltrue([
      for id in output.by_ids_template_ids : id == var.health_check_template_id
    ])
    error_message = "health_check_template_ids query should only return the requested template ids, got: ${jsonencode(output.by_ids_template_ids)}"
  }

  assert {
    condition = alltrue([
      for name in output.by_ids_template_names : length(name) > 0
    ])
    error_message = "every template returned by the id query should expose a non-empty name, got: ${jsonencode(output.by_ids_template_names)}"
  }
}

# ---------------------------------------------------------------------------
# Re-read: a second apply re-runs DescribeHealthCheckTemplates against the real
# cloud (refresh) — the enumeration must stay consistent.
# ---------------------------------------------------------------------------
run "reread_health_check_templates_is_stable" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.all.id) > 0
    error_message = "id should be a fresh non-empty token on re-read"
  }

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.health_check_templates != null
    error_message = "health_check_templates should still be a non-null list on re-read"
  }

  # Same region, same query → the same identity set (no duplicates, ids still
  # well-formed, projections still aligned with the list).
  assert {
    condition     = length(distinct(output.all_template_ids)) == length(output.all_template_ids)
    error_message = "re-read should still yield unique health_check_template_id values, got: ${jsonencode(output.all_template_ids)}"
  }

  assert {
    condition = alltrue([
      for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates :
      can(regex("^hct-[0-9a-zA-Z]+$", t.health_check_template_id)) && length(t.health_check_template_name) > 0
    ])
    error_message = "re-read templates should still expose a valid hct- id and a non-empty name"
  }

  # The name-filtered and id-queried data sources are re-read in the same apply
  # and must keep answering with the same identity.
  assert {
    condition = alltrue([
      for name in output.by_name_template_names : name == var.health_check_template_name
    ])
    error_message = "the HealthCheckTemplateName filter should still return only ${var.health_check_template_name} on re-read, got: ${jsonencode(output.by_name_template_names)}"
  }

  assert {
    condition     = contains(output.by_ids_template_ids, var.health_check_template_id)
    error_message = "the id query should still return ${var.health_check_template_id} on re-read, got: ${jsonencode(output.by_ids_template_ids)}"
  }
}
