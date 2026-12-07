# Mock tests for the tencentcloud_teo_ip_group_references_1207 data source
# (DescribeIPGroupReferences, TEO v20220901).
#
# The data source has two Required String/Int64 query arguments (zone_id /
# group_id) and a Computed ListNestedAttribute (references) plus a
# random-token id. The id is mocked through override_data so no real API call
# is issued.
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and then fails with
# "expected object type, found tuple"), so references is left unmocked and is
# asserted to be an empty list; the element-level mapping (zone_id /
# entity_* / sub_entity_*) is covered by the Go unit tests in the provider
# repository.

# Only the provider computed attributes are mocked: override_data cannot
# replace attributes that come from the configuration (zone_id / group_id),
# those always keep the configured value.
override_data {
  target = data.tencentcloud_teo_ip_group_references_1207.example
  values = {
    id = "token-mock-1207-0001"
  }
}

override_data {
  target = data.tencentcloud_teo_ip_group_references_1207.from_vars
  values = {
    id = "token-mock-1207-0002"
  }
}

# Schema layer: both Required arguments accepted, Optional-free schema plans
# cleanly, and the configured values are echoed back by the plan.
run "plan_required_arguments" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.zone_id == "zone-mock1207"
    error_message = "zone_id should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.group_id == 38300
    error_message = "group_id should keep the configured IP group id (Int64)"
  }
}

# Apply + override: the provider has to accept the configuration and write the
# mocked read result into state (random-token id is provider generated).
run "read_static_configuration" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.id == "token-mock-1207-0001"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.zone_id == "zone-mock1207" && data.tencentcloud_teo_ip_group_references_1207.example.group_id == 38300
    error_message = "query inputs should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_ip_group_references_1207.example.references) == 0
    error_message = "an empty mocked result must map to an empty references list instead of a null value"
  }
}

# Variable wiring: the Required arguments are resolved from input variables,
# including the numeric group_id conversion.
run "read_from_variables" {
  command = apply

  variables {
    zone_id  = "zone-mock9999"
    group_id = 12345
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.from_vars.id == "token-mock-1207-0002"
    error_message = "id should resolve to the mocked random token of the second data source"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.from_vars.zone_id == "zone-mock9999"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.from_vars.group_id == 12345
    error_message = "group_id should come from var.group_id as a number"
  }

  assert {
    condition     = length(data.tencentcloud_teo_ip_group_references_1207.from_vars.references) == 0
    error_message = "references should stay an empty list for the mocked empty result"
  }
}
