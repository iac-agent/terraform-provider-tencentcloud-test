# Mock tests for the tencentcloud_teo_acceleration_domains_1216_03 data source
# (DescribeAccelerationDomains, TEO v2022-09-01).
#
# override_data replaces the data source result so the provider Read never
# calls the cloud API. The value of a mock test is the schema layer (plan
# validates the configuration against the provider schema) plus resolution of
# the computed attributes / outputs.

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.minimal
  values = {
    id      = "mock-teo-acceleration-domains-minimal"
    zone_id = "zone-mock0001"
  }
}

override_data {
  target = data.tencentcloud_teo_acceleration_domains_1216_03.filtered
  values = {
    id      = "mock-teo-acceleration-domains-filtered"
    zone_id = "zone-mock0001"
  }
}

run "plan_minimal_zone_id" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value during plan"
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

run "plan_with_optional_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value during plan"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters) == 1 && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].name == "domain-name" && tolist(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].values) == tolist(["www.example.com"]) && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].fuzzy == true
    error_message = "filters should keep the configured nested name/values/fuzzy during plan"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.order == "created_on" && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.direction == "desc" && data.tencentcloud_teo_acceleration_domains_1216_03.filtered.match == "any"
    error_message = "order/direction/match should keep the configured values during plan"
  }
}

run "apply_minimal_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.id == "mock-teo-acceleration-domains-minimal"
    error_message = "id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.minimal.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value"
  }

  assert {
    condition     = output.minimal_domains_count == 0
    error_message = "acceleration_domains output should resolve to an empty list when no domains are returned"
  }
}

run "apply_filtered_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.id == "mock-teo-acceleration-domains-filtered"
    error_message = "id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].name == "domain-name" && tolist(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].values) == tolist(["www.example.com"])
    error_message = "filters should keep the configured nested conditions"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.acceleration_domains != null && length(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.acceleration_domains) == 0
    error_message = "acceleration_domains should be a known empty list"
  }

  assert {
    condition     = length(output.filtered_domain_names) == 0 && output.filtered_first_domain_status == ""
    error_message = "outputs derived from acceleration_domains should resolve when the list is empty"
  }
}
