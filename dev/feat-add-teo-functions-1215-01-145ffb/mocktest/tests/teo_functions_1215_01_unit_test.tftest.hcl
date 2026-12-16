# Mock tests for the tencentcloud_teo_functions_1215_01 data source
# (DescribeFunctions, TEO v20220901).
#
# Authoritative data (IACP interface tree + provider schema):
#   zone_id      string        Required
#   function_ids list(string)  Optional
#   filters      list(object)  Optional { name string (Required), values list(string) (Required) }
#   id           string        Computed (random token, fwHelper.BuildToken())
#   functions    list(object)  Computed
#     - function_id                    string
#     - zone_id                        string
#     - name                           string
#     - remark                         string
#     - content                        string
#     - domain                         string
#     - domain_compliance_restrictions list(object) { reason, region }
#     - create_time                    string
#     - update_time                    string
#
# override_data replaces the data source result, so the provider Read never
# calls the cloud API. The value of a mock test is therefore the schema layer
# (plan validates the configuration against the provider schema) plus the
# resolution of the computed object types; the per-element cloud response
# mapping is covered by the Go unit tests in the provider repository.
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and then fails with
# "expected object type, found tuple"), so `functions` is left unmocked; the
# mocked scalar computed `id` at least proves the read result reaches state.

override_data {
  target = data.tencentcloud_teo_functions_1215_01.minimal
  values = {
    id = "token-mock-1215-0001"
  }
}

override_data {
  target = data.tencentcloud_teo_functions_1215_01.full
  values = {
    id = "token-mock-1215-0002"
  }
}

override_data {
  target = data.tencentcloud_teo_functions_1215_01.from_vars
  values = {
    id = "token-mock-1215-0003"
  }
}

# Schema layer: only the Required argument supplied, every Optional argument
# (function_ids, filters) omitted -> the provider schema must accept it.
run "plan_zone_id_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.minimal.zone_id == "zone-mock1215"
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.minimal.function_ids == null
    error_message = "an omitted Optional function_ids must stay null (and must not break the plan)"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.minimal.filters == null
    error_message = "an omitted Optional filters must stay null (and must not break the plan)"
  }
}

# Schema layer: the Optional function_ids (list of string) and the two-block
# filters (list of objects with Required name + Required values) are accepted.
run "plan_with_ids_and_filters" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_teo_functions_1215_01.full.function_ids) == 2
    error_message = "function_ids should keep the two configured function ids"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.full.function_ids[0] == "fn-mock0001"
    error_message = "function_ids must stay an ordered list of string"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.full.filters[0].name == "name"
    error_message = "filters[0].name should keep the configured filter field"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.full.filters[1].values[0] == "created by mock test"
    error_message = "filters[1].values must resolve as a list of string at index 0"
  }
}

# Apply + override: the configuration is accepted end-to-end by the provider
# and the mocked read result (id) is written into state; the unmocked computed
# functions list must resolve to an empty list and the output projections over
# it must resolve as well.
run "apply_minimal_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.minimal.id == "token-mock-1215-0001"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.minimal.zone_id == "zone-mock1215"
    error_message = "the Required zone_id query input should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_functions_1215_01.minimal.functions) == 0
    error_message = "the unmocked functions list must resolve to an empty list, not break resolution"
  }
}

# Apply + override with the filtered configuration: the provider must accept
# it, the query inputs stay in state, and the computed object projections
# (function_id / domain / domain_compliance_restrictions[].reason) resolve.
run "apply_full_read" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.full.id == "token-mock-1215-0002"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_functions_1215_01.full.filters) == 2
    error_message = "both configured filters blocks should be preserved in state"
  }

  assert {
    condition     = length(output.full_function_ids) == 0 && length(output.full_function_domains) == 0 && length(output.full_compliance_reasons) == 0
    error_message = "the function_id / domain / compliance reason projections must resolve over an empty functions list"
  }
}

# Variable wiring: zone_id comes from var.zone_id and function_ids from
# var.function_ids (list of string).
run "apply_from_variables" {
  command = apply

  variables {
    zone_id      = "zone-mock9999"
    function_ids = ["fn-mock9999"]
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.from_vars.zone_id == "zone-mock9999"
    error_message = "zone_id should come from var.zone_id"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.from_vars.function_ids[0] == "fn-mock9999"
    error_message = "function_ids should come from var.function_ids"
  }
}
