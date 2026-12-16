# Mock tests for the tencentcloud_teo_acceleration_domains_1216_01 data source
# (DescribeAccelerationDomains, TEO v20220901).
#
# Authoritative data (IACP interface tree + provider schema):
#   zone_id   string          Required
#   filters   list(object)    Optional { name string (Required), values list(string) (Required), fuzzy bool (Optional) }
#   order     string          Optional
#   direction string          Optional
#   match     string          Optional
#   id        string          Computed (random token, fwHelper.BuildToken())
#   acceleration_domains list(object) Computed
#     - zone_id, domain_name, domain_status, cname, ipv6_status,
#       identification_status, origin_protocol, http_origin_port,
#       https_origin_port, created_on, modified_on
#     - ownership_verification, origin_detail, certificate, compliance_restrictions
#
# override_data replaces the data source result, so the provider Read never
# calls the cloud API. The value of a mock test is therefore the schema layer
# (plan validates the configuration against the provider schema) plus the
# resolution of the computed object types; the per-element cloud response
# mapping is covered by the Go unit tests in the provider repository.
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and then fails with
# "expected object type, found tuple"), so `acceleration_domains` is left
# unmocked; the mocked scalar computed `id` at least proves the read result
# reaches state.

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_01.minimal
  values = {
    id = "token-mock-1216-0001"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_01.full
  values = {
    id = "token-mock-1216-0002"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_01.from_vars
  values = {
    id = "token-mock-1216-0003"
  }
}

# Schema layer: only the Required argument supplied, every Optional argument
# (filters, order, direction, match) omitted -> the provider schema must accept it.
run "plan_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.minimal.zone_id == "zone-mock1216"
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.minimal.filters == null
    error_message = "an omitted Optional filters must stay null (and must not break the plan)"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.minimal.order == null && data.tencentcloud_teo_acceleration_domains_1216_01.minimal.direction == null && data.tencentcloud_teo_acceleration_domains_1216_01.minimal.match == null
    error_message = "omitted Optional order / direction / match must stay null (and must not break the plan)"
  }
}

# Schema layer: the Optional filters (list of objects with Required name +
# Required values and Optional fuzzy) plus order / direction / match are accepted.
run "plan_with_filters_and_sorting" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_01.full.filters) == 2
    error_message = "filters should keep the two configured filter blocks"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.full.filters[0].name == "domain-name"
    error_message = "filters[0].name should keep the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.full.filters[1].values[1] == "COS"
    error_message = "filters[1].values must resolve as a list of string at index 1"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.full.filters[0].fuzzy == false
    error_message = "filters[0].fuzzy should keep the configured boolean"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.full.order == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_01.full.direction == "asc" && data.tencentcloud_teo_acceleration_domains_1216_01.full.match == "all"
    error_message = "order / direction / match should keep the configured strings"
  }
}

# Apply + override: the configuration is accepted end-to-end by the provider
# and the mocked read result (id) is written into state; the unmocked computed
# acceleration_domains list must resolve to an empty list and the output
# projection over it must resolve as well.
run "apply_minimal_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.minimal.id == "token-mock-1216-0001"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.minimal.zone_id == "zone-mock1216"
    error_message = "the Required zone_id query input should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_01.minimal.acceleration_domains) == 0
    error_message = "the unmocked acceleration_domains list must resolve to an empty list, not break resolution"
  }
}

# Apply + override with the filtered configuration: the provider must accept
# it, the query inputs stay in state, and the computed object projections
# (domain_name / domain_status / origin_detail.origin_type) resolve.
run "apply_full_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.full.id == "token-mock-1216-0002"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_01.full.filters) == 2
    error_message = "both configured filters blocks should be preserved in state"
  }

  assert {
    condition     = length(output.full_domain_names) == 0 && length(output.full_domain_statuses) == 0 && length(output.full_origin_types) == 0
    error_message = "the domain_name / domain_status / origin_type projections must resolve over an empty acceleration_domains list"
  }
}

# Variable wiring: zone_id / order / direction / match / filters[].values come
# from input variables.
run "apply_from_variables" {
  command = apply

  variables {
    zone_id       = "zone-mock9999"
    order         = "created_on"
    direction     = "desc"
    match         = "any"
    filter_values = ["var-mock9999.example.com"]
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.from_vars.zone_id == "zone-mock9999"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.from_vars.direction == "desc" && data.tencentcloud_teo_acceleration_domains_1216_01.from_vars.order == "created_on"
    error_message = "order / direction should come from var.order / var.direction"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_01.from_vars.filters[0].values[0] == "var-mock9999.example.com"
    error_message = "filters[0].values should come from var.filter_values"
  }
}
