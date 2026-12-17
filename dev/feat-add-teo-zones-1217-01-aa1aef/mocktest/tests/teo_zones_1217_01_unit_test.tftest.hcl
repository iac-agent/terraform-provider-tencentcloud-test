# Mock tests for tencentcloud_teo_zones_1217_01 (DescribeZones, TEO 2022-09-01).
#
# Authoritative ResourceParamSchema:
#   filters   list(object)  Optional
#     name    string        Required
#     values  list(string)  Required
#     fuzzy   bool          Optional
#   order     string        Optional
#   direction string        Optional
#   id        string        Computed (random token)
#   zones     list(object)  Computed
#     zone_id, zone_name, alias_zone_name, area, type, status, cname_status,
#     active_status, lock_status, paused, is_fake, cname_speed_up,
#     created_on, modified_on, tags[{tag_key,tag_value}],
#     resources[{id,pay_mode,...,sv[...]}], work_mode_infos[...], etc.
#
# override_data replaces the data source result so the provider Read never
# calls the cloud API. Mock values are self-consistent fake values.

override_data {
  target = data.tencentcloud_teo_zones_1217_01.minimal
  values = {
    id = "token-mock-1217-min"
  }
}

override_data {
  target = data.tencentcloud_teo_zones_1217_01.full
  values = {
    id = "token-mock-1217-full"
  }
}

override_data {
  target = data.tencentcloud_teo_zones_1217_01.from_vars
  values = {
    id = "token-mock-1217-vars"
  }
}

# Schema layer: all Optional inputs omitted must plan successfully.
run "plan_minimal_optional_omitted" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.minimal.filters == null
    error_message = "omitted Optional filters must stay null"
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.minimal.order == null && data.tencentcloud_teo_zones_1217_01.minimal.direction == null
    error_message = "omitted Optional order/direction must stay null"
  }
}

# Schema layer: filters list with Required name/values and Optional fuzzy,
# plus Optional order/direction strings.
run "plan_with_filters_and_order" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.full.filters[0].name == "zone-name"
    error_message = "filters.name should accept the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.full.filters[0].values == tolist(["mock-1217.example.com"])
    error_message = "filters.values should accept a list of strings"
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.full.filters[0].fuzzy == false
    error_message = "filters.fuzzy should accept a boolean"
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.full.order == "create-time" && data.tencentcloud_teo_zones_1217_01.full.direction == "desc"
    error_message = "order/direction should accept string values"
  }
}

# Apply + override on the minimal configuration.
run "apply_minimal_zone_list" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.minimal.id != ""
    error_message = "id should be populated"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.minimal.zones) == 0 && output.minimal_zone_count == 0
    error_message = "mocked empty zones list should resolve"
  }
}

# Apply + override with filters: config accepted end-to-end and nested
# projections over the authoritative zones attributes resolve.
run "apply_filtered_zones_projection" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.full.id == "token-mock-1217-full"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.full.filters) == 1 && data.tencentcloud_teo_zones_1217_01.full.filters[0].fuzzy == false
    error_message = "the configured filters should be preserved in state"
  }

  assert {
    condition     = length(output.full_resource_projections) == 0 && length(output.full_tag_projections) == 0 && length(output.full_work_mode_projections) == 0
    error_message = "nested projections over zones should resolve on a mocked empty list"
  }
}

# Variable wiring: filters come from var.filters.
run "apply_from_variables" {
  command = apply

  variables {
    filters = [
      {
        name   = "zone-id"
        values = ["zone-mock1217"]
        fuzzy  = false
      }
    ]
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.from_vars.filters[0].name == "zone-id"
    error_message = "filters.name should come from var.filters"
  }

  assert {
    condition     = output.from_vars_filter_values == tolist(["zone-mock1217"])
    error_message = "filters.values should come from var.filters"
  }
}
