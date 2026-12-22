# Mock tests for the tencentcloud_tione_events data source
# (DescribeEvents, tione v20211111).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * `service` is Required (TRAIN | NOTEBOOK | INFER | BATCH);
#   * every other query argument is Optional:
#       ti_project_id string       -> TiProjectId
#       service_id    string       -> ServiceId
#       start_time    string       -> StartTime (RFC3339)
#       end_time      string       -> EndTime (RFC3339)
#       order         string       -> Order (ASC | DESC)
#       order_field   string       -> OrderField (FirstTimestamp | LastTimestamp)
#       filters       list(object) -> Filters { name, values, negative, fuzzy }
#   * `id` is a Computed random token (JSON resource_id = fwHelper.BuildToken());
#   * `events` is a Computed list of objects
#     { id, message, first_timestamp, last_timestamp, count, type,
#       resource_kind, resource_name }.
#
# Mock mode never executes the provider Read (override_data replaces the whole
# data source result); the value of these runs is the schema validation
# Terraform performs on plan, plus reference/output resolution on apply.
#
# Terraform cannot build a "list of object" value for a framework
# ListNestedAttribute inside override_data (tuple vs object type error), so
# `events` is not mocked; Terraform synthesizes an empty list and the
# per-element mapping is covered by the provider's Go unit tests
# (tencentcloud/services/tione/data_source_tc_tione_events_test.go).

override_data {
  target = data.tencentcloud_tione_events.minimal
  values = {
    id = "mock-tione-events-token-minimal-6fa948"
  }
}

override_data {
  target = data.tencentcloud_tione_events.full
  values = {
    id = "mock-tione-events-token-full-6fa948"
  }
}

# Schema check: only `service` is Required, so a block with just that argument
# must pass plan; omitted Optional arguments stay null and the computed list
# plans to a non-null (empty) list.
run "plan_minimal" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_events.minimal.service == "TRAIN"
    error_message = "required argument service should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_tione_events.minimal.ti_project_id == null && data.tencentcloud_tione_events.minimal.service_id == null && data.tencentcloud_tione_events.minimal.start_time == null && data.tencentcloud_tione_events.minimal.filters == null
    error_message = "omitted Optional arguments must stay null instead of being defaulted by the schema"
  }

  assert {
    condition     = data.tencentcloud_tione_events.minimal.events != null && length(data.tencentcloud_tione_events.minimal.events) == 0
    error_message = "the computed events list should plan to a non-null (empty) list"
  }
}

# Schema check: the full query configuration (every Optional argument plus the
# nested filters list-of-object) must be accepted at plan.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_events.full.service == "NOTEBOOK" && data.tencentcloud_tione_events.full.service_id == "nb-mock-pod-12345" && data.tencentcloud_tione_events.full.ti_project_id == "ti-mock-project-0001"
    error_message = "service / service_id / ti_project_id should plan correctly"
  }

  assert {
    condition     = data.tencentcloud_tione_events.full.start_time == "2024-11-14T16:00:00+08:00" && data.tencentcloud_tione_events.full.end_time == "2024-11-14T17:00:00+08:00"
    error_message = "start_time / end_time should plan correctly"
  }

  assert {
    condition     = data.tencentcloud_tione_events.full.order == "DESC" && data.tencentcloud_tione_events.full.order_field == "LastTimestamp"
    error_message = "order / order_field should plan correctly"
  }

  assert {
    condition     = length(data.tencentcloud_tione_events.full.filters) == 1 && data.tencentcloud_tione_events.full.filters[0].name == "Type" && data.tencentcloud_tione_events.full.filters[0].values == tolist(["Warning"]) && data.tencentcloud_tione_events.full.filters[0].negative == false && data.tencentcloud_tione_events.full.filters[0].fuzzy == false
    error_message = "nested filters object should accept name / values / negative / fuzzy"
  }
}

# Apply + override: minimal configuration (only Required `service`) is accepted
# end to end and the generated id resolves.
run "apply_minimal" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_events.minimal.id == "mock-tione-events-token-minimal-6fa948" && data.tencentcloud_tione_events.minimal.service == "TRAIN"
    error_message = "minimal data source should keep the mocked token as id and the configured service"
  }
}

# Apply + override: full configuration is accepted, references and outputs
# resolve through the id and events attributes.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_events.full.id == "mock-tione-events-token-full-6fa948" && output.full_events_id == "mock-tione-events-token-full-6fa948"
    error_message = "full data source id should be exposed and resolvable via output"
  }

  assert {
    condition     = data.tencentcloud_tione_events.full.service == "NOTEBOOK" && data.tencentcloud_tione_events.full.service_id == "nb-mock-pod-12345" && data.tencentcloud_tione_events.full.order_field == "LastTimestamp" && data.tencentcloud_tione_events.full.filters[0].name == "Type"
    error_message = "configured query arguments and nested filters should be retained in state"
  }

  assert {
    condition     = data.tencentcloud_tione_events.full.events != null && output.full_events_count == 0
    error_message = "events list should resolve via references and outputs"
  }
}
