# Mock tests for the tencentcloud_teo_custom_groups_1207 data source
# (DescribeCustomGroups, TEO v20220901).
#
# Authoritative data (IACP interface tree + provider schema):
#   zone_id      string      Required
#   group_types  list(string) Optional
#   id           string      Computed   (random token)
#   custom_groups list(object) Computed
#     - group_id                string
#     - group_name              string
#     - group_type              string
#     - group_items             list(object) { content, item_type }
#     - group_item_total_count  number
#     - ref_count               number
#
# override_data replaces the data source result, so the provider Read never
# calls the cloud API. The value of a mock test is therefore the schema layer
# (plan validates the configuration against the provider schema) plus the
# resolution of the computed object types; the per-element field mapping is
# covered by the Go unit tests in the provider repository.
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and then fails with
# "expected object type, found tuple"), so `custom_groups` is left unmocked and
# is asserted to be an empty list; only the scalar computed `id` is mocked.

override_data {
  target = data.tencentcloud_teo_custom_groups_1207.minimal
  values = {
    id = "token-mock-1207-0001"
  }
}

override_data {
  target = data.tencentcloud_teo_custom_groups_1207.full
  values = {
    id = "token-mock-1207-0002"
  }
}

override_data {
  target = data.tencentcloud_teo_custom_groups_1207.from_vars
  values = {
    id = "token-mock-1207-0003"
  }
}

# Schema layer: only the Required argument supplied, the Optional group_types
# is omitted -> the provider schema must accept the configuration.
run "plan_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.minimal.zone_id == "zone-mock1207"
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.minimal.group_types == null
    error_message = "an omitted Optional group_types must stay null (and must not break the plan)"
  }
}

# Schema layer: the Optional list(string) group_types is accepted with its
# documented enum values.
run "plan_with_group_types" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_custom_groups_1207.full.group_types) == 2
    error_message = "group_types should keep the two configured group type strings"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.full.group_types[0] == "TLSFingerprint"
    error_message = "group_types must stay an ordered list of string"
  }
}

# Apply + override: the configuration is accepted end-to-end by the provider
# and the mocked read result is written into state.
run "apply_minimal_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.minimal.id == "token-mock-1207-0001"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.minimal.zone_id == "zone-mock1207"
    error_message = "the Required zone_id query input should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_custom_groups_1207.minimal.custom_groups) == 0
    error_message = "a mocked empty result must map to an empty custom_groups list, not a null value"
  }
}

# Apply + override with the filtered (group_types) configuration: the provider
# must accept it and the nested projections must resolve.
run "apply_full_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.full.id == "token-mock-1207-0002"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_custom_groups_1207.full.custom_groups) == 0
    error_message = "an unmocked result must map to an empty custom_groups list, not a null value"
  }

  assert {
    condition     = length(output.full_group_ids) == 0 && length(output.full_group_item_contents) == 0
    error_message = "the group_id / group_items[].content projections must resolve over an empty custom_groups list"
  }
}

# Variable wiring: zone_id comes from var.zone_id and group_types from
# var.group_types (list(string)).
run "apply_from_variables" {
  command = apply

  variables {
    zone_id     = "zone-mock9999"
    group_types = ["Referer"]
  }

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.from_vars.zone_id == "zone-mock9999"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_groups_1207.from_vars.group_types[0] == "Referer"
    error_message = "group_types should come from var.group_types"
  }
}
