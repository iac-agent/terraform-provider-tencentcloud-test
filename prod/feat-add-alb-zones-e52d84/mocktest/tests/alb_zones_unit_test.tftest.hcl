# Mock tests for the tencentcloud_alb_zones data source
# (DescribeZones, alb v20251030; no request parameters, outputs id and the
# computed zones list with local_name / zone_id / zone_status).
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and fails with
# "expected object type, found tuple"; function calls such as tolist() are
# rejected in override values), so only the scalar id is mocked and zones
# stays an empty list; the element mapping (LocalName / ZoneId / ZoneStatus)
# is covered by the provider's Go unit tests. Assertions below only check
# schema acceptance, attribute references and output resolution.

override_data {
  target = data.tencentcloud_alb_zones.example
  values = {
    id = "mock-alb-zones-token-0001"
  }
}

run "plan_alb_zones_no_inputs" {
  command = plan
}

run "read_alb_zones_apply" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_zones.example.id == "mock-alb-zones-token-0001"
    error_message = "data source id should resolve from the mocked id token"
  }

  assert {
    condition     = length(data.tencentcloud_alb_zones.example.zones) == 0
    error_message = "zones should be an empty list when the list-of-object is not mocked"
  }

  assert {
    condition     = output.alb_zones_id == "mock-alb-zones-token-0001" && output.alb_zone_count == 0
    error_message = "outputs should resolve from the data source attributes"
  }

  assert {
    condition     = length(output.alb_zone_ids) == 0
    error_message = "splat expression over zones[*].zone_id should resolve against the schema"
  }
}
