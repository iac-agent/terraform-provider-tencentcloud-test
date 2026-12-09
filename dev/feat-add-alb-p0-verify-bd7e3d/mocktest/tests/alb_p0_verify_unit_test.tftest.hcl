# Mock tests for the tencentcloud_alb_p0_verify data source
# (DescribeTargetGroupTargets, ALB v2025-10-30).
#
# Schema (authoritative): required target_group_id; optional filters (list of
# object{name, values}); computed targets (list of object{eni_id, port,
# target_id, target_ip, target_name, target_status, target_type, weight}) and
# computed id (random token, JSON resource_id = fwHelper.BuildToken()).
#
# In mock mode the provider's Read is not executed: override_data supplies the
# values, so the value of these tests is (a) the provider schema accepting the
# configuration at plan time (required/optional/nested typing) and (b) the
# configured query inputs round-tripping through state. Element-level target
# mapping is covered by the Go unit tests in the provider repository
# (tencentcloud/services/alb/data_source_tc_alb_p0_verify_test.go).

override_data {
  target = data.tencentcloud_alb_p0_verify.instance
  values = {
    id              = "mock-p0-verify-token-a"
    target_group_id = "lbtg-8p2k9x1m"
  }
}

override_data {
  target = data.tencentcloud_alb_p0_verify.ip_filtered
  values = {
    id              = "mock-p0-verify-token-b"
    target_group_id = "lbtg-3f7d5n2q"
    filters = [
      {
        name   = "TargetIp"
        values = ["10.0.1.15", "10.0.1.16"]
      }
    ]
  }
}

# Required argument only: the optional filters block must be omittable and the
# configuration must be accepted by the provider schema at plan time.
run "plan_required_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance.target_group_id == "lbtg-8p2k9x1m"
    error_message = "target_group_id should keep the configured query input"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance.filters == null
    error_message = "omitted filters should stay null"
  }
}

# Optional filters block supplied: the nested name/values mapping must be
# accepted by the schema.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].name == "TargetIp"
    error_message = "filters name should keep the configured value"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].values) == 2 && data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].values[1] == "10.0.1.16"
    error_message = "filters values should keep both configured values in order"
  }
}

# apply + override: the configuration is accepted by the provider, outputs and
# references resolve.
run "query_targets_by_target_group" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance.id == "mock-p0-verify-token-a" && output.instance_id == "mock-p0-verify-token-a"
    error_message = "computed id token should be exposed to state and outputs"
  }

  assert {
    condition     = output.instance_target_group_id == "lbtg-8p2k9x1m"
    error_message = "target_group_id should round-trip into outputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.instance.targets) == 0
    error_message = "mocked targets should be the empty list"
  }
}

run "query_targets_with_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_p0_verify.ip_filtered.id == "mock-p0-verify-token-b" && data.tencentcloud_alb_p0_verify.ip_filtered.id != data.tencentcloud_alb_p0_verify.instance.id
    error_message = "the filtered instance should get its own computed id token"
  }

  assert {
    condition     = output.filtered_filter_name == "TargetIp" && length(output.filtered_filter_values) == 2
    error_message = "filters should round-trip through state into outputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.ip_filtered.targets) == 0
    error_message = "mocked targets should be the empty list"
  }
}
