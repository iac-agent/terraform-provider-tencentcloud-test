# Mock tests for the tencentcloud_teo_multi_path_gateways_1215 data source
# (DescribeMultiPathGateways, TEO v2022-09-01).
#
# Authoritative schema:
#   zone_id  string       Required
#   filters  list(object) Optional { name Required string,
#                                    values Required list(string) }
#   id       string       Computed (random token)
#   gateways list(object) Computed { gateway_id, gateway_name, gateway_type,
#                                    gateway_port, status, gateway_ip,
#                                    region_id,
#                                    lines[{line_id, line_type, line_address,
#                                           proxy_id, rule_id}],
#                                    need_confirm }
#
# override_data replaces the data source result, so the provider Read never
# calls the cloud API. Terraform 1.11's override_data cannot construct a
# list-of-object value for a framework ListNestedAttribute ("expected object
# type, found tuple"), so the computed gateways list is left unmocked and
# asserted empty; the test value is the schema layer (plan validation of the
# query inputs) plus end-to-end configuration acceptance and output/ projection
# resolution.

override_data {
  target = data.tencentcloud_teo_multi_path_gateways_1215.minimal
  values = {
    id      = "token-mock-1215-min"
    zone_id = "zone-mock1215-min"
  }
}

override_data {
  target = data.tencentcloud_teo_multi_path_gateways_1215.full
  values = {
    id      = "token-mock-1215-full"
    zone_id = "zone-mock1215"
  }
}

override_data {
  target = data.tencentcloud_teo_multi_path_gateways_1215.from_vars
  values = {
    id = "token-mock-1215-vars"
  }
}

# Schema layer: filters omitted -> Optional argument may stay null.
run "plan_minimal_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.minimal.zone_id == "zone-mock1215-min"
    error_message = "Required zone_id should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.minimal.filters == null
    error_message = "an omitted Optional filters must stay null"
  }
}

# Schema layer: filters list with Required name and values.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.full.filters[0].name == "gateway-type"
    error_message = "filters.name should accept the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.full.filters[0].values == tolist(["cloud"])
    error_message = "filters.values should accept a list of strings"
  }

  assert {
    condition     = length(data.tencentcloud_teo_multi_path_gateways_1215.full.filters) == 1
    error_message = "filters should keep exactly the one configured filter block"
  }
}

# Apply + override on the minimal configuration.
run "apply_minimal_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.minimal.id == "token-mock-1215-min"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.minimal.zone_id == "zone-mock1215-min"
    error_message = "the configured zone_id should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_multi_path_gateways_1215.minimal.gateways) == 0 && output.minimal_gateway_count == 0
    error_message = "an unmocked gateways result must resolve to an empty list"
  }
}

# Apply + override with filters: configuration accepted end-to-end and the
# computed nested projections resolve over gateways.
run "apply_filtered_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.full.id == "token-mock-1215-full"
    error_message = "id should be the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_multi_path_gateways_1215.full.filters) == 1 && data.tencentcloud_teo_multi_path_gateways_1215.full.filters[0].values == tolist(["cloud"])
    error_message = "the configured filters should be preserved in state"
  }

  assert {
    condition     = output.full_first_gateway_id == null && length(output.full_gateway_projections) == 0
    error_message = "the gateway_id / nested attribute projections must resolve over an empty gateways list"
  }
}

# Variable wiring: zone_id and filters come from input variables.
run "apply_from_variables" {
  command = apply

  variables {
    zone_id = "zone-mock1215-var2"
    filters = [
      {
        name   = "keyword"
        values = ["mock-gateway"]
      }
    ]
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.from_vars.zone_id == "zone-mock1215-var2"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.from_vars.filters[0].name == "keyword" && data.tencentcloud_teo_multi_path_gateways_1215.from_vars.filters[0].values == tolist(["mock-gateway"])
    error_message = "filters should come from var.filters"
  }
}
