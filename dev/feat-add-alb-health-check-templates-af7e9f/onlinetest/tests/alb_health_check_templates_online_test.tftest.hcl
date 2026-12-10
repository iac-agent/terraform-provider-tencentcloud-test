# Online tests for the tencentcloud_alb_health_check_templates data source
# (ALB v2025-10-30: DescribeHealthCheckTemplates, framework stack).
#
# No override_data / mock block: every assertion reads the value the provider
# stored after a real DescribeHealthCheckTemplates call.
#
# Authoritative shape (IACP interface tree + provider schema):
#   * filters                    Optional list(object{ name, values })
#     — Name (Required) supports HealthCheckTemplateName, HealthCheckProtocol
#       and tag filtering; Values (Required) is the value list.
#   * health_check_template_ids  Optional list(string) — id format hct-xxxx.
#   * id                         Computed — random token (fwHelper.BuildToken()).
#   * health_check_templates     Computed — list(object) with 16 leaf attributes
#     (create_time, health_check_codes, health_check_healthy_threshold,
#      health_check_host, health_check_http_version, health_check_interval,
#      health_check_method, health_check_path, health_check_port,
#      health_check_protocol, health_check_template_id,
#      health_check_template_name, health_check_timeout,
#      health_check_unhealthy_threshold, modify_time, tags{tag_key,tag_value}).
#
# The data source is read-only (no Create/Update/Delete), so the lifecycle
# coverage is Read (four argument shapes) plus a second apply that re-runs Read
# against the real cloud (re-read stability). Nothing is created remotely and no
# existing resource is modified: `terraform test` teardown is a no-op, so the
# case leaves no residue and can be destroyed completely.

# ---------------------------------------------------------------------------
# Read (1/5): full enumeration — both query arguments omitted.
# ---------------------------------------------------------------------------
run "read_all_health_check_templates" {
  command = apply

  # (1) id must be non-empty: it is a random token built at read time, so a
  # non-empty value proves Read ran and persisted state.
  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.all.id) > 0
    error_message = "id (random token generated at read time) should not be empty"
  }

  # A non-null, non-empty list: the region must offer at least one health check
  # template for the data source to be useful (and for the name / id values the
  # following runs derive from it).
  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.health_check_templates != null && length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) > 0
    error_message = "DescribeHealthCheckTemplates should return at least one health check template in region ${var.region}, got an empty list"
  }

  # (2) read-back of the queried fields against the real cloud response.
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

  # Template ids are the stable identity of a template: unique per region.
  assert {
    condition     = length(distinct(output.all_template_ids)) == length(output.all_template_ids)
    error_message = "health_check_template_id values should be unique, got: ${jsonencode(output.all_template_ids)}"
  }

  # The projections over the nested attributes must cover every element.
  assert {
    condition     = length(output.all_template_names) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_protocols) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_numeric_params) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_codes) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) && length(output.all_template_timestamps) == length(data.tencentcloud_alb_health_check_templates.all.health_check_templates)
    error_message = "the projections over health_check_templates should cover every element of the list"
  }

  # Numeric parameters must sit inside the ranges documented by the API — this
  # proves the uint64 -> number mapping does not corrupt the read-back values.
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

  # Nested list attribute: health_check_codes must be a non-null list of
  # non-empty strings (HTTP/HTTPS: http_Nxx, GRPC/GRPCS: numbers or ranges).
  assert {
    condition = alltrue([
      for codes in output.all_template_codes :
      codes != null && alltrue([for c in codes : length(c) > 0])
    ])
    error_message = "health_check_codes should be a non-null list of non-empty strings, got: ${jsonencode(output.all_template_codes)}"
  }

  # Nested-nested object: tags must flatten to "key=value" pairs with a key.
  assert {
    condition = alltrue([
      for pair in output.all_template_tag_pairs : length(pair) > 1
    ])
    error_message = "every tag should expose a non-empty tag_key/tag_value pair, got: ${jsonencode(output.all_template_tag_pairs)}"
  }

  # create_time / modify_time are documented response fields; Read must write
  # them (null would mean the field was never mapped into state).
  assert {
    condition = alltrue([
      for ts in output.all_template_timestamps :
      ts.create_time != null && ts.modify_time != null
    ])
    error_message = "create_time / modify_time should not be null after Read"
  }
}

# ---------------------------------------------------------------------------
# Read (2/5): filters[].name = HealthCheckTemplateName (filter applied).
# ---------------------------------------------------------------------------
run "query_by_template_name_filter" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_name.id) > 0
    error_message = "id (random token generated at read time) should not be empty for the name-filtered query"
  }

  # The name filter must return at least one template (the value is taken from
  # the unfiltered read) and every returned template must be named after the
  # filter value (strcontains tolerates a name filter that matches on a
  # substring; an exact-match filter satisfies it as well).
  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_name.health_check_templates) >= 1
    error_message = "the HealthCheckTemplateName filter for ${output.filter_template_name} should return at least one template, got an empty list"
  }

  assert {
    condition = alltrue([
      for name in output.by_name_template_names :
      length(name) > 0 && strcontains(name, output.filter_template_name)
    ])
    error_message = "every template returned by the HealthCheckTemplateName filter should be named after ${output.filter_template_name}, got: ${jsonencode(output.by_name_template_names)}"
  }
}

# ---------------------------------------------------------------------------
# Read (3/5): filters[].name = HealthCheckProtocol (filter applied).
# ---------------------------------------------------------------------------
run "query_by_protocol_filter" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_protocol.id) > 0
    error_message = "id (random token generated at read time) should not be empty for the protocol-filtered query"
  }

  # Every returned template must carry the requested protocol (proves the
  # list(string) filter value reaches the real DescribeHealthCheckTemplates).
  assert {
    condition = alltrue([
      for p in output.by_protocol_template_protocols : p == var.health_check_protocol_filter
    ])
    error_message = "every template returned by the HealthCheckProtocol filter should have protocol ${var.health_check_protocol_filter}, got: ${jsonencode(output.by_protocol_template_protocols)}"
  }

  # The filtered result must be a subset of the unfiltered enumeration: the same
  # region, the same templates, only narrowed.
  assert {
    condition = alltrue([
      for name in output.by_protocol_template_names :
      contains(output.all_template_names, name)
    ])
    error_message = "the protocol-filtered query should only return templates present in the unfiltered enumeration, got: ${jsonencode(output.by_protocol_template_names)}"
  }

  # If the region does hold a template of that protocol (checked on the
  # unfiltered read), the filter must not silently drop it.
  assert {
    condition = !contains(output.all_template_protocols, var.health_check_protocol_filter) || length(output.by_protocol_template_protocols) >= 1
    error_message = "region ${var.region} has ${var.health_check_protocol_filter} templates but the HealthCheckProtocol filter returned none"
  }
}

# ---------------------------------------------------------------------------
# Read (4/5): health_check_template_ids — exact lookup by id.
# ---------------------------------------------------------------------------
run "query_by_template_ids" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.by_ids.id) > 0
    error_message = "id (random token generated at read time) should not be empty for the id-queried data source"
  }

  # The requested id must be returned, and nothing else.
  assert {
    condition     = contains(output.by_ids_template_ids, output.filter_template_id)
    error_message = "the queried health_check_template_id ${output.filter_template_id} should appear in health_check_templates[].health_check_template_id, got: ${jsonencode(output.by_ids_template_ids)}"
  }

  assert {
    condition = alltrue([
      for id in output.by_ids_template_ids : id == output.filter_template_id
    ])
    error_message = "health_check_template_ids query should only return the requested template ids, got: ${jsonencode(output.by_ids_template_ids)}"
  }

  assert {
    condition = alltrue([
      for name in output.by_ids_template_names : length(name) > 0
    ])
    error_message = "every template returned by the id query should expose a non-empty name, got: ${jsonencode(output.by_ids_template_names)}"
  }

  # The id query and the unfiltered enumeration must agree on the name of the
  # same template id (both come from the same DescribeHealthCheckTemplates).
  assert {
    condition     = alltrue([for name in output.by_ids_template_names : contains(output.all_template_names, name)])
    error_message = "the names read back through the id query (${jsonencode(output.by_ids_template_names)}) should match the names seen in the unfiltered enumeration"
  }
}

# ---------------------------------------------------------------------------
# Read (5/5): a second apply re-runs DescribeHealthCheckTemplates against the
# real cloud (refresh) — the result must stay consistent (read stability).
# ---------------------------------------------------------------------------
run "reread_health_check_templates_is_stable" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_alb_health_check_templates.all.id) > 0
    error_message = "id should be a fresh non-empty token on re-read"
  }

  assert {
    condition     = data.tencentcloud_alb_health_check_templates.all.health_check_templates != null && length(data.tencentcloud_alb_health_check_templates.all.health_check_templates) > 0
    error_message = "re-read should still return a non-empty health_check_templates list"
  }

  # Same region, same query -> same identity set: no duplicates, ids still
  # well-formed, names still non-empty.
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

  # The name-filtered / protocol-filtered / id-queried data sources are re-read
  # in the same apply and must answer with the same identity.
  assert {
    condition = alltrue([
      for name in output.by_name_template_names :
      length(name) > 0 && strcontains(name, output.filter_template_name)
    ])
    error_message = "the HealthCheckTemplateName filter should still return only names matching ${output.filter_template_name} on re-read, got: ${jsonencode(output.by_name_template_names)}"
  }

  assert {
    condition     = contains(output.by_ids_template_ids, output.filter_template_id)
    error_message = "the id query should still return ${output.filter_template_id} on re-read, got: ${jsonencode(output.by_ids_template_ids)}"
  }

  assert {
    condition = alltrue([
      for p in output.by_protocol_template_protocols : p == var.health_check_protocol_filter
    ])
    error_message = "the HealthCheckProtocol filter should still return only ${var.health_check_protocol_filter} on re-read, got: ${jsonencode(output.by_protocol_template_protocols)}"
  }
}
