# Mock tests for tencentcloud_teo_zones_1215 (DescribeZones, TEO 2022-01-06).
#
# Authoritative ResourceParamSchema:
#   filters  list(object) Optional
#     name   string        Required
#     values list(string)  Required
#     fuzzy  bool          Optional
#   id       string        Computed (random token)
#   zones    list(object)  Computed
#     id, name, original_name_servers (set), name_servers (set), status, type,
#     paused, cname_speed_up, cname_status, tags[{tag_key,tag_value}],
#     resources[{id, pay_mode, create_time, enable_time, expire_time,
#                status, sv[{key,value}], auto_renew_flag, plan_id, area}],
#     created_on, modified_on, area
#
# override_data replaces the data source result so the provider Read never
# calls the cloud API. Mock values are self-consistent fake cloud values.

override_data {
  target = data.tencentcloud_teo_zones_1215.minimal
  values = {
    id = "token-mock-1215-min"
  }
}

override_data {
  target = data.tencentcloud_teo_zones_1215.full
  values = {
    id = "token-mock-1215-full"
  }
}

override_data {
  target = data.tencentcloud_teo_zones_1215.from_vars
  values = {
    id = "token-mock-1215-vars"
  }
}

# Schema layer: optional filters omitted must plan successfully.
run "plan_minimal_filters_omitted" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_zones_1215.minimal.filters == null
    error_message = "omitted Optional filters must stay null"
  }
}

# Schema layer: filters list with Required name/values and Optional fuzzy.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_zones_1215.full.filters[0].name == "name"
    error_message = "filters.name should accept the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1215.full.filters[0].values == tolist(["zone-mock1215.example.com"])
    error_message = "filters.values should accept a list of strings"
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1215.full.filters[0].fuzzy == false
    error_message = "filters.fuzzy should accept a boolean"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.full.filters) == 1
    error_message = "filters should keep exactly the one configured filter block"
  }
}

# Apply + override on the minimal configuration.
run "apply_minimal_zone_list" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_zones_1215.minimal.id != ""
    error_message = "id should be populated"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.minimal.zones) == 0 && output.minimal_zone_count == 0
    error_message = "mocked empty zones list should resolve"
  }
}

# Apply + override with filters: config accepted end-to-end and nested
# projections over the authoritative zones attributes resolve.
run "apply_filtered_zones_projection" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_zones_1215.full.id == "token-mock-1215-full"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.full.filters) == 1 && data.tencentcloud_teo_zones_1215.full.filters[0].fuzzy == false
    error_message = "the configured filters should be preserved in state"
  }

  assert {
    condition     = length(output.full_resource_projections) == 0 && length(output.full_tag_projections) == 0
    error_message = "nested projections over zones should resolve on a mocked empty list"
  }
}

# Variable wiring: filters come from var.filters.
run "apply_from_variables" {
  command = apply

  variables {
    filters = [
      {
        name   = "tagKey"
        values = ["env"]
        fuzzy  = false
      }
    ]
  }

  assert {
    condition     = data.tencentcloud_teo_zones_1215.from_vars.filters[0].name == "tagKey"
    error_message = "filters.name should come from var.filters"
  }

  assert {
    condition     = output.from_vars_filter_values == tolist(["env"])
    error_message = "filters.values should come from var.filters"
  }
}
