# Mock tests for tencentcloud_teo_acceleration_domains_1216_03
# (DescribeAccelerationDomains, TEO v2022-09-01).
#
# Authoritative schema:
#   zone_id              string        Required
#   filters              list(object)  Optional
#     name               string        Required
#     values             list(string)  Required
#     fuzzy              bool          Optional
#   order                string        Optional
#   direction            string        Optional
#   match                string        Optional
#   id                   string        Computed (random token)
#   acceleration_domains list(object)  Computed
#     zone_id, domain_name, domain_status, cname, ipv6_status,
#     identification_status, ownership_verification{dns_verification{...},
#     file_verification{...}, ns_verification{name_servers}},
#     origin_detail{...}, origin_protocol, http_origin_port, https_origin_port,
#     certificate{...}, created_on, modified_on,
#     compliance_restrictions[{reason, region}]
#
# override_data replaces the data source result so the provider Read never
# calls the cloud API. Terraform override_data cannot build a list-of-object
# value for a framework ListNestedAttribute (NestedObject requires an exact
# object type, while override_data always produces a tuple), so only the scalar
# Computed `id` is mocked; acceleration_domains stays the empty list from mock
# state. The schema layer (plan) is the real validation value here.

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.minimal
  values = {
    id = "token-mock-1216-03-minimal"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.filtered
  values = {
    id = "token-mock-1216-03-filtered"
  }
}

# Schema layer: Required zone_id with all Optional arguments omitted.
run "plan_minimal_optional_omitted" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.zone_id == "zone-mock1216"
    error_message = "zone_id should come from var.zone_id during plan"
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

# Schema layer: all Optional arguments populated with authoritative types.
run "plan_full_optional_args" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters) == 1 && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].name == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].fuzzy == true
    error_message = "filters should accept name/values/fuzzy with the authoritative types"
  }

  assert {
    condition     = tolist(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].values) == tolist(["mock.example.com", "mock2.example.com"])
    error_message = "filters.values should come from var.domain_filter_values"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.order == "created_on" && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.direction == "desc" && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.match == "all"
    error_message = "order/direction/match should accept the configured string values"
  }
}

# Apply + override: config accepted end-to-end and outputs resolve.
run "apply_minimal_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.id == "token-mock-1216-03-minimal"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.minimal.acceleration_domains) == 0 && output.minimal_domains_count == 0
    error_message = "acceleration_domains output should resolve to an empty list on mocked empty result"
  }
}

run "apply_filtered_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.id == "token-mock-1216-03-filtered"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = output.filtered_filters_name == "domain-name" && tolist(output.filtered_filters_values) == tolist(["mock.example.com", "mock2.example.com"])
    error_message = "filters should be preserved in state and projected through outputs"
  }

  assert {
    condition     = length(output.filtered_domain_names) == 0
    error_message = "domain name projection should resolve on the mocked empty acceleration_domains list"
  }
}
