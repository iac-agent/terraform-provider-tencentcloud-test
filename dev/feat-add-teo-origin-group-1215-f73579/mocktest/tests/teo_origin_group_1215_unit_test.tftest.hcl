# Mock tests for the tencentcloud_teo_origin_group_1215 data source
# (DescribeOriginGroup, TEO v2022-09-01).
#
# Authoritative schema:
#   zone_id       string       Optional
#   filters       list(object) Optional  { name Required string,
#                                          values Required list(string),
#                                          fuzzy Optional bool }
#   id            string       Computed  (random token)
#   origin_groups list(object) Computed  { group_id, name, type,
#                                          records[{record, type, record_id,
#                                                   weight, private,
#                                                   private_parameters[{name,
#                                                                       value}]}],
#                                          references[{instance_type,
#                                                      instance_id,
#                                                      instance_name, zone_id,
#                                                      zone_name,
#                                                      alias_zone_name}],
#                                          create_time, update_time,
#                                          host_header }
#
# override_data replaces the data source result, so the provider Read never
# calls the cloud API. Terraform 1.11's override_data cannot construct a
# list-of-object value for a framework ListNestedAttribute ("expected object
# type, found tuple"), so the computed origin_groups list is left unmocked and
# asserted empty; the schema layer (plan validation of the query inputs) and
# the resolution of the computed nested projections are what these tests cover.

override_data {
  target = data.tencentcloud_teo_origin_group_1215.minimal
  values = {
    id      = "token-mock-1215-min"
    zone_id = "zone-mock1215-min"
  }
}

override_data {
  target = data.tencentcloud_teo_origin_group_1215.full
  values = {
    id      = "token-mock-1215-full"
    zone_id = "zone-mock1215"
  }
}

override_data {
  target = data.tencentcloud_teo_origin_group_1215.from_vars
  values = {
    id = "token-mock-1215-vars"
  }
}

# Schema layer: filters omitted -> Optional argument may stay null.
run "plan_minimal_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.minimal.zone_id == "zone-mock1215-min"
    error_message = "zone_id (Optional) should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.minimal.filters == null
    error_message = "an omitted Optional filters must stay null"
  }
}

# Schema layer: filters list with Required name/values and Optional fuzzy.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.full.filters[0].name == "origin-group-name"
    error_message = "filters.name should accept the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.full.filters[0].values == tolist(["example-origin-group"])
    error_message = "filters.values should accept a list of strings"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.full.filters[0].fuzzy == false
    error_message = "filters.fuzzy should accept a boolean"
  }

  assert {
    condition     = length(data.tencentcloud_teo_origin_group_1215.full.filters) == 1
    error_message = "filters should keep exactly the one configured filter block"
  }
}

# Apply + override on the minimal configuration.
run "apply_minimal_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.minimal.id == "token-mock-1215-min"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.minimal.zone_id == "zone-mock1215-min"
    error_message = "the configured zone_id should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_origin_group_1215.minimal.origin_groups) == 0 && output.minimal_origin_group_count == 0
    error_message = "an unmocked origin_groups result must resolve to an empty list"
  }
}

# Apply + override with filters: configuration accepted end-to-end and the
# computed nested projections resolve over origin_groups.
run "apply_filtered_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.full.id == "token-mock-1215-full"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_origin_group_1215.full.filters) == 1 && data.tencentcloud_teo_origin_group_1215.full.filters[0].fuzzy == false
    error_message = "the configured filters should be preserved in state"
  }

  assert {
    condition     = output.full_first_group_id == null && length(output.full_record_projections) == 0 && length(output.full_reference_projections) == 0
    error_message = "the group_id / records / references projections must resolve over an empty origin_groups list"
  }
}

# Variable wiring: zone_id and filters come from input variables.
run "apply_from_variables" {
  command = apply

  variables {
    zone_id = "zone-mock1215-var2"
    filters = [
      {
        name   = "origin-group-id"
        values = ["origin-mock0002"]
        fuzzy  = false
      }
    ]
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.from_vars.zone_id == "zone-mock1215-var2"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.from_vars.filters[0].values == tolist(["origin-mock0002"])
    error_message = "filters.values should come from var.filters"
  }
}
