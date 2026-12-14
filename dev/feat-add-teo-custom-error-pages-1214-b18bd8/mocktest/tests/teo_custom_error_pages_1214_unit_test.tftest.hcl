# Mock unit tests for the tencentcloud_teo_custom_error_pages_1214 data source
# (DescribeCustomErrorPages, TEO v2022-09-01).
#
# Authoritative schema: zone_id (Required), filters (Optional list of
# {name (Required), values (Required list(string)), fuzzy (Optional bool)}),
# error_pages (Computed list of
# {page_id, zone_id, name, content_type, description, content,
#  references[{business_id}]}), id (Computed).
#
# Note: Terraform's override_data cannot construct a list-of-object value for a
# framework ListNestedAttribute (it fails with "expected object type, found
# tuple"), so the computed error_pages list is left unmocked (empty). The test
# value is the provider schema accepting the configuration at plan time and the
# configured query inputs round-tripping; element mapping is covered by the Go
# unit tests in the provider repository.

override_data {
  target = data.tencentcloud_teo_custom_error_pages_1214.example
  values = {
    id      = "mock-token-1214-example"
    zone_id = "zone-mock1214"
  }
}

override_data {
  target = data.tencentcloud_teo_custom_error_pages_1214.minimal
  values = {
    id      = "mock-token-1214-minimal"
    zone_id = "zone-mock1214-min"
  }
}

run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.example.filters[0].name == "name"
    error_message = "filters.name should accept the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.example.filters[0].values == tolist(["mock-error-page"])
    error_message = "filters.values should accept a list of strings"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.example.filters[0].fuzzy == true
    error_message = "filters.fuzzy should accept a boolean"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.example.zone_id == "zone-mock1214"
    error_message = "zone_id should be accepted by the data source schema"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.minimal.zone_id == "zone-mock1214-min"
    error_message = "optional filters may be omitted in the data source configuration"
  }
}

run "apply_mock_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.example.id == "mock-token-1214-example"
    error_message = "data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1214.example.zone_id == "zone-mock1214"
    error_message = "zone_id should keep the configured query input"
  }

  assert {
    condition     = length(data.tencentcloud_teo_custom_error_pages_1214.example.error_pages) == 0
    error_message = "unmocked error_pages list should be an empty list"
  }

  assert {
    condition     = output.error_page_count == 0
    error_message = "output derived from error_pages should be resolvable"
  }

  assert {
    condition     = output.example_zone_id == "zone-mock1214"
    error_message = "output derived from the data source should be resolvable"
  }
}
