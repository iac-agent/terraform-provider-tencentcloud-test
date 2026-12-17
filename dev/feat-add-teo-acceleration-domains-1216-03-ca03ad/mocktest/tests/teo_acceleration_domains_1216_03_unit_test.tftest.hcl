# Mock tests for tencentcloud_teo_acceleration_domains_1216_03
# (DescribeAccelerationDomains, TEO v2022-09-01).
#
# Authoritative schema:
#   zone_id    string       Required
#   filters    list(object) Optional  { name Required string,
#                                       values Required list(string),
#                                       fuzzy Optional bool }
#   order      string       Optional
#   direction  string       Optional
#   match      string       Optional
#   id         string       Computed (random token)
#   acceleration_domains list(object) Computed
#     zone_id, domain_name, domain_status, cname, ipv6_status,
#     identification_status, ownership_verification[...], origin_detail[...],
#     origin_protocol, http_origin_port, https_origin_port, certificate[...],
#     created_on, modified_on, compliance_restrictions[{reason, region}]
#
# override_data replaces the data source result, so the provider Read never
# calls the cloud API. Terraform 1.11 override_data cannot construct a
# list-of-object value for a framework ListNestedAttribute, so the computed
# acceleration_domains list is left unmocked (null) and only projected to
# make sure the nested attribute schema resolves; the schema layer (plan
# validation of the query inputs) is the part with real provider validation
# power.

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.minimal
  values = {
    id      = "token-mock-1216-min"
    zone_id = "zone-mock1216-min"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.full
  values = {
    id      = "token-mock-1216-full"
    zone_id = "zone-mock1216"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars
  values = {
    id      = "token-mock-1216-vars"
    zone_id = "zone-mock1216-vars"
  }
}

# Schema layer: only the Required zone_id, all Optional arguments omitted.
run "plan_minimal_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.zone_id == "zone-mock1216-min"
    error_message = "Required zone_id should accept the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.filters == null
    error_message = "omitted Optional filters must stay null"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.order == null && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.direction == null && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.match == null
    error_message = "omitted Optional order/direction/match must stay null"
  }
}

# Schema layer: full Optional inputs (filters list, order/direction/match).
run "plan_with_optional_inputs" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[0].name == "domain-name"
    error_message = "filters.name should accept the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[0].values == tolist(["mock1216.example.com"])
    error_message = "filters.values should accept a list of strings"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[0].fuzzy == false
    error_message = "filters.fuzzy should accept a boolean"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.order == "created_on" && data.tencentcloud_teo_acceleration_domains_1216_03.full.direction == "desc" && data.tencentcloud_teo_acceleration_domains_1216_03.full.match == "any"
    error_message = "order/direction/match Optional strings should accept the configured values"
  }
}

# Apply + override on the minimal configuration.
run "apply_minimal_domain_list" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.id == "token-mock-1216-min" && data.tencentcloud_teo_acceleration_domains_1216_03.minimal.id != ""
    error_message = "id should be populated by the mocked random token"
  }

  assert {
    condition     = output.minimal_domain_count == 0
    error_message = "projection over the unmocked acceleration_domains list should resolve"
  }
}

# Apply + override with the full configuration: config accepted end-to-end
# and nested projections over the authoritative acceleration_domains
# attributes resolve.
run "apply_filtered_domains_projection" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.full.id == "token-mock-1216-full"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.full.filters) == 1 && data.tencentcloud_teo_acceleration_domains_1216_03.full.filters[0].fuzzy == false
    error_message = "the configured filters should be preserved in state"
  }

  assert {
    condition     = length(output.full_domain_name_projection) == 0 && length(output.full_domain_status_projection) == 0 && length(output.full_domain_nested_projections) == 0
    error_message = "nested projections over acceleration_domains should resolve on the mocked list"
  }
}

# Variable wiring: zone_id / filters come from variables.
run "apply_from_variables" {
  command = apply

  variables {
    zone_id = "zone-mock1216-override"
    filters = [
      {
        name   = "origin-type"
        values = ["IP_DOMAIN"]
        fuzzy  = true
      }
    ]
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars.filters[0].name == "origin-type"
    error_message = "filters.name should come from var.filters"
  }

  assert {
    condition     = output.from_vars_filter_values == tolist(["IP_DOMAIN"]) && output.from_vars_zone_id == "zone-mock1216-override"
    error_message = "filters.values and zone_id should come from the variables"
  }
}
