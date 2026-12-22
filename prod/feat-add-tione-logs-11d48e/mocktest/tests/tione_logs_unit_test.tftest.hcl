# Mock tests for the tencentcloud_tione_logs data source
# (DescribeLogs, tione v20211111).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * `service` is Required (TRAIN | NOTEBOOK | INFER | BATCH);
#   * every other query argument is Optional:
#       ti_project_id string       -> TiProjectId
#       start_time    string       -> StartTime (RFC3339)
#       end_time      string       -> EndTime (RFC3339)
#       service_id    string       -> ServiceId
#       pod_name      string       -> PodName (trailing * wildcard supported)
#       order         string       -> Order (ASC | DESC)
#       order_field   string       -> OrderField (Timestamp)
#       log_stream    string       -> LogStream (stdout | stderr)
#       filters       list(object) -> Filters { name, values, negative, fuzzy }
#   * `id` is a Computed random token (JSON resource_id = fwHelper.BuildToken());
#   * `content` is a Computed list of objects
#     { id, message, pod_name, timestamp, pkg_id, pkg_log_id }.
#
# Mock mode never executes the provider Read (override_data replaces the whole
# data source result); the value of these runs is the schema validation
# Terraform performs on plan, plus reference/output resolution on apply.
#
# Terraform cannot build a "list of object" value for a framework
# ListNestedAttribute inside override_data (tuple vs object type error), so
# `content` is not mocked; Terraform synthesizes an empty list and the
# per-element mapping is covered by the provider's Go unit tests
# (tencentcloud/services/tione/data_source_tc_tione_logs_test.go).

override_data {
  target = data.tencentcloud_tione_logs.minimal
  values = {
    id = "mock-tione-logs-token-minimal-11d48e"
  }
}

override_data {
  target = data.tencentcloud_tione_logs.full
  values = {
    id = "mock-tione-logs-token-full-11d48e"
  }
}

# Schema check: only `service` is Required, so a block with just that argument
# must pass plan; omitted Optional arguments stay null and the computed list
# plans to a non-null (empty) list.
run "plan_minimal" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_logs.minimal.service == "TRAIN"
    error_message = "required argument service should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.minimal.service_id == null && data.tencentcloud_tione_logs.minimal.pod_name == null && data.tencentcloud_tione_logs.minimal.filters == null && data.tencentcloud_tione_logs.minimal.log_stream == null
    error_message = "omitted Optional arguments must stay null instead of being defaulted by the schema"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.minimal.content != null && length(data.tencentcloud_tione_logs.minimal.content) == 0
    error_message = "the computed content list should plan to a non-null (empty) list"
  }
}

# Schema check: the full query configuration (every Optional argument plus the
# nested filters list-of-object) must be accepted at plan.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_logs.full.service == "NOTEBOOK" && data.tencentcloud_tione_logs.full.service_id == "nb-mock-123456789" && data.tencentcloud_tione_logs.full.pod_name == "nb-pod-0*"
    error_message = "service / service_id / pod_name should plan correctly"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.full.ti_project_id == "ti-mock-project-0001" && data.tencentcloud_tione_logs.full.start_time == "2024-11-14T16:00:00+08:00" && data.tencentcloud_tione_logs.full.end_time == "2024-11-14T17:00:00+08:00"
    error_message = "ti_project_id / start_time / end_time should plan correctly"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.full.order == "DESC" && data.tencentcloud_tione_logs.full.order_field == "Timestamp" && data.tencentcloud_tione_logs.full.log_stream == "stdout"
    error_message = "order / order_field / log_stream should plan correctly"
  }

  assert {
    condition     = length(data.tencentcloud_tione_logs.full.filters) == 1 && data.tencentcloud_tione_logs.full.filters[0].name == "Key" && data.tencentcloud_tione_logs.full.filters[0].values == tolist(["error"]) && data.tencentcloud_tione_logs.full.filters[0].negative == false && data.tencentcloud_tione_logs.full.filters[0].fuzzy == false
    error_message = "nested filters object should accept name / values / negative / fuzzy"
  }
}

# Apply + override: minimal configuration (only Required `service`) is accepted
# end to end and the generated id resolves.
run "apply_minimal" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_logs.minimal.id == "mock-tione-logs-token-minimal-11d48e" && data.tencentcloud_tione_logs.minimal.service == "TRAIN"
    error_message = "minimal data source should keep the mocked token as id and the configured service"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.minimal.content != null && length(data.tencentcloud_tione_logs.minimal.content) == 0
    error_message = "minimal content should resolve as a non-null empty list"
  }
}

# Apply + override: full configuration is accepted, references and outputs
# resolve through the id attribute.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_logs.full.id == "mock-tione-logs-token-full-11d48e" && output.full_logs_id == "mock-tione-logs-token-full-11d48e"
    error_message = "full data source id should be exposed and resolvable via output"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.full.service == "NOTEBOOK" && data.tencentcloud_tione_logs.full.service_id == "nb-mock-123456789" && data.tencentcloud_tione_logs.full.log_stream == "stdout" && data.tencentcloud_tione_logs.full.filters[0].name == "Key"
    error_message = "configured query arguments and nested filters should be retained in state"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.full.content != null && output.full_logs_content_count == 0
    error_message = "content list should resolve via references and outputs"
  }
}
