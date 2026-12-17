# Mock tests for the tencentcloud_teo_acceleration_domains_1216_03 data source
# (DescribeAccelerationDomains, TEO v20220901, framework stack).
#
# Authoritative schema (IACP interface tree + provider schema):
#   zone_id   string        Required
#   filters   list(object)  Optional { name   string       Required,
#                                      values list(string) Required,
#                                      fuzzy  bool         Optional }
#   order     string        Optional
#   direction string        Optional
#   match     string        Optional
#   id        string        Computed (random token, fwHelper.BuildToken())
#   acceleration_domains list(object) Computed
#     zone_id, domain_name, domain_status, cname, ipv6_status,
#     identification_status, ownership_verification, origin_detail,
#     origin_protocol, http_origin_port, https_origin_port, certificate,
#     created_on, modified_on, compliance_restrictions
#
# Under override_data the provider Read never calls the cloud API; the value of
# these tests is the schema layer (plan validates every argument against the
# provider schema) plus the resolution of the computed object types through
# outputs.

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.minimal
  values = {
    id = "token-mock-1216-03-bd68ff-01"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.full
  values = {
    id = "token-mock-1216-03-bd68ff-02"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars
  values = {
    id = "token-mock-1216-03-bd68ff-03"
  }
}

# Schema layer: only the Required zone_id supplied, every Optional argument
# (filters, order, direction, match) omitted -> plan must succeed.
run "plan_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.zone_id == "zone-mock121603"
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.filters == null && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.order == null && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.direction == null && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.match == null
    error_message = "omitted Optional filters / order / direction / match must stay null and must not break the plan"
  }
}

# Schema layer: Optional filters (list of objects with Required name + Required
# values + Optional fuzzy) plus order / direction / match.
run "plan_with_filters_and_sorting" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.full.filters) == 2 && data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[0].name == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[0].fuzzy == false
    error_message = "filters[].name / values / fuzzy should be accepted by the provider schema and keep the configured values"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[1].values[1] == "COS" && data.tencentcloud_teo_acceleration_domains_1216_03.full.order == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_03.full.direction == "asc" && data.tencentcloud_teo_acceleration_domains_1216_03.full.match == "all"
    error_message = "filters[1].values must resolve as a list(string) and order / direction / match keep their configured strings"
  }
}

# Apply + override on the minimal configuration: the config is accepted
# end-to-end and the projections over acceleration_domains resolve.
run "apply_minimal_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.id != "" && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.zone_id == "zone-mock121603"
    error_message = "id should be a non-empty token and zone_id should be echoed, got id=${data.tencentcloud_teo_acceleration_domains_1216_03.minimal.id}"
  }

  assert {
    condition     = output.minimal_domain_count == 0
    error_message = "projection over the acceleration_domains list should resolve to an empty list when no domains are mocked"
  }
}

# Apply + override with the full configuration: config accepted end-to-end and
# projections over the nested computed object type resolve.
run "apply_full_projection" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.id != ""
    error_message = "the full configuration should be accepted end-to-end and produce a non-empty id token"
  }

  assert {
    condition     = length(output.full_domain_names) == 0 && length(output.full_domain_statuses) == 0 && length(output.full_origin_types) == 0
    error_message = "projections over acceleration_domains / origin_detail should resolve on the empty mocked list"
  }
}

# Variable wiring: zone_id / filters[].values come from input variables.
run "apply_from_variables" {
  command = apply

  variables {
    zone_id       = "zone-mock121603-override"
    filter_values = ["override121603.example.com"]
  }

  assert {
    condition     = output.from_vars_zone_id == "zone-mock121603-override"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = output.from_vars_filter_values == tolist(["override121603.example.com"]) && data.tencentcloud_teo_acceleration_domains_1216_03.from_vars.filters[0].fuzzy == true
    error_message = "filters[].values and fuzzy should come from the configured variables / literals"
  }
}
