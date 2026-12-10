# Mock tests for the tencentcloud_alb_zones data source
# (DescribeZones, ALB v20251030, read-only query).
#
# Authoritative shape (from the assess payload / provider schema):
#   * no input argument at all (DescribeZones takes no Request parameter, so
#     the data source is a full enumeration of the region's zones);
#   * computed `id`  - random token (JSON resource_id = fwHelper.BuildToken());
#   * computed `zones` - list of object{local_name, zone_id, zone_status}.
#
# Mock mode does not execute the provider Read. What these runs verify is the
# part Terraform really checks against the provider: the schema (a data source
# with zero configurable arguments is accepted at plan/apply, `zones` and `id`
# are computed-only) and that references to every element attribute of the
# nested `zones` list type-check and resolve through outputs.
#
# Terraform 1.11 cannot build a "list of object" value for a framework
# ListNestedAttribute inside override_data (it always yields a tuple and fails
# with "expected object type, found tuple"; function calls and variables are
# rejected in override values), so `zones` is not mocked and Terraform
# synthesizes an empty list. The per-element mapping (local_name / zone_id /
# zone_status written into state) is covered by the Go unit tests in the
# provider repository
# (tencentcloud/services/alb/data_source_tc_alb_zones_test.go).

override_data {
  target = data.tencentcloud_alb_zones.all
  values = {
    id = "mock-alb-zones-token-b3a036"
  }
}

# plan: the data source must be planable without configuring any argument, and
# the computed nested list must not be a null value.
run "plan_without_arguments" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_zones.all.id == "mock-alb-zones-token-b3a036"
    error_message = "the data source should be planable with an empty configuration"
  }

  assert {
    condition     = data.tencentcloud_alb_zones.all.zones != null && length(data.tencentcloud_alb_zones.all.zones) == 0
    error_message = "the computed zones list should plan to an empty (non-null) list"
  }
}

# apply + override: the configuration is accepted by the provider end to end and
# the random-token id reaches state and outputs.
run "apply_read_zones" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_zones.all.id == "mock-alb-zones-token-b3a036" && output.zones_id == "mock-alb-zones-token-b3a036"
    error_message = "the computed id token should be exposed to state and outputs"
  }

  assert {
    condition     = length(output.zone_ids) == 0 && length(output.zone_local_names) == 0 && length(output.zone_statuses) == 0
    error_message = "projections over the zones list attributes should resolve"
  }
}

# Element attribute references: every leaf of the nested object
# (local_name / zone_id / zone_status) must exist on the element type, so the
# three for-expressions below have to validate.
run "apply_element_attribute_references" {
  command = apply

  assert {
    condition     = length([for z in data.tencentcloud_alb_zones.all.zones : "${z.local_name}|${z.zone_id}|${z.zone_status}"]) == length(data.tencentcloud_alb_zones.all.zones)
    error_message = "zones elements must expose local_name, zone_id and zone_status"
  }

  assert {
    condition     = data.tencentcloud_alb_zones.all.id != null && length(data.tencentcloud_alb_zones.all.id) > 0
    error_message = "the data source id should be a non-empty random token"
  }
}
