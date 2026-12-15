# Mock tests for the tencentcloud_teo_functions_1215 data source
# (DescribeFunctions, TEO v2022-09-01).
#
# Schema-level plan runs validate that the provider accepts the configuration
# (required zone_id, optional function_ids / filters omitted or provided).
# Apply runs override the cloud API response with self-consistent fake values.

override_data {
  target = data.tencentcloud_teo_functions_1215.minimal
  values = {
    id      = "mock-teo-functions-minimal"
    zone_id = "zone-mock0001"
  }
}

override_data {
  target = data.tencentcloud_teo_functions_1215.filtered
  values = {
    id           = "mock-teo-functions-filtered"
    zone_id      = "zone-mock0001"
    function_ids = ["ef-mock0001", "ef-mock0002"]
  }
}

run "plan_minimal_zone_id" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_functions_1215.minimal.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value during plan"
  }
}

run "plan_with_optional_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_functions_1215.filtered.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value during plan"
  }

  assert {
    condition     = length(data.tencentcloud_teo_functions_1215.filtered.function_ids) == 2 && tolist(data.tencentcloud_teo_functions_1215.filtered.function_ids) == tolist(["ef-mock0001", "ef-mock0002"])
    error_message = "function_ids should keep the configured list during plan"
  }

  assert {
    condition     = length(data.tencentcloud_teo_functions_1215.filtered.filters) == 2 && data.tencentcloud_teo_functions_1215.filtered.filters[0].name == "name" && tolist(data.tencentcloud_teo_functions_1215.filtered.filters[0].values) == tolist(["mock-function"])
    error_message = "filters should keep the configured nested name/values during plan"
  }
}

run "apply_minimal_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_functions_1215.minimal.id == "mock-teo-functions-minimal"
    error_message = "id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215.minimal.zone_id == "zone-mock0001"
    error_message = "zone_id should keep the configured value"
  }

  assert {
    condition     = output.minimal_functions_count == 0
    error_message = "functions output should resolve to an empty list when no functions are returned"
  }
}

run "apply_filtered_override" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_functions_1215.filtered.id == "mock-teo-functions-filtered"
    error_message = "id should be the mocked token"
  }

  assert {
    condition     = tolist(data.tencentcloud_teo_functions_1215.filtered.function_ids) == tolist(["ef-mock0001", "ef-mock0002"])
    error_message = "function_ids should keep the configured list"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215.filtered.filters[1].name == "remark" && tolist(data.tencentcloud_teo_functions_1215.filtered.filters[1].values) == tolist(["mock-remark"])
    error_message = "filters should keep the configured nested conditions"
  }

  assert {
    condition     = length(output.filtered_function_ids) == 0 && output.filtered_first_function_domain == ""
    error_message = "functions-derived outputs should resolve when functions is empty"
  }
}
