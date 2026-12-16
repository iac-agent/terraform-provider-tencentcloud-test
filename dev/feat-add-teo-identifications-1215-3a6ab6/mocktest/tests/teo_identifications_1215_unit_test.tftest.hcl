# Mock tests for the tencentcloud_teo_identifications_1215 data source
# (DescribeIdentifications, TEO v2022-09-01).
#
# The data source takes a Required filters list (name/values) and exposes a
# Computed identifications list. Terraform 1.11 override_data cannot build a
# list-of-object value for the framework ListNestedAttribute identifications
# element shape, so identifications is not mocked explicitly and stays the
# empty list from mock state. Schema-level verification (required filters,
# accepted filter shape, variable wiring, outputs) is done here; the
# element-level mapping is covered by the provider's Go unit tests
# (data_source_tc_teo_identifications_1215_test.go).

override_data {
  target = data.tencentcloud_teo_identifications_1215.example
  values = {
    id = "mock-teo-identifications-token"
    filters = [
      {
        name   = "zone-name"
        values = ["example.com"]
      },
    ]
  }
}

run "plan_identifications_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_identifications_1215.example.filters[0].name == "zone-name"
    error_message = "filters[0].name should keep the configured zone-name filter"
  }

  assert {
    condition     = data.tencentcloud_teo_identifications_1215.example.filters[0].values[0] == var.zone_name
    error_message = "filters[0].values[0] should resolve to the zone_name variable value"
  }
}

run "apply_identifications_with_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_identifications_1215.example.id == "mock-teo-identifications-token"
    error_message = "data source id should resolve to the mocked token"
  }

  assert {
    condition     = output.filter_name == "zone-name"
    error_message = "output filter_name should be wired to filters[0].name"
  }

  assert {
    condition     = output.filter_values[0] == "example.com"
    error_message = "output filter_values should be wired to filters[0].values"
  }

  assert {
    condition     = length(data.tencentcloud_teo_identifications_1215.example.identifications) == 0
    error_message = "unmocked identifications should be an empty list in mock state"
  }
}

run "apply_identifications_with_zone_name_variable" {
  command = apply

  variables {
    zone_name = "mock-zone.example.com"
  }

  override_data {
    target = data.tencentcloud_teo_identifications_1215.example
    values = {
      id = "mock-teo-identifications-token-2"
      filters = [
        {
          name   = "zone-name"
          values = ["mock-zone.example.com"]
        },
      ]
    }
  }

  assert {
    condition     = data.tencentcloud_teo_identifications_1215.example.identifications != null
    error_message = "identifications should be a known list value even when empty"
  }

  assert {
    condition     = output.filter_values[0] == "mock-zone.example.com"
    error_message = "filter values should reflect the overridden zone_name variable"
  }
}
