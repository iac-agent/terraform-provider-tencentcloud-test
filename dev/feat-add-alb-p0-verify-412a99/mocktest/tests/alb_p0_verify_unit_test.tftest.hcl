# Mock tests for the tencentcloud_alb_p0_verify data source
# (DescribeTargetGroupTargets, ALB v2025-10-30).
#
# Authoritative schema:
#   required : target_group_id (string)
#   optional : filters (list of object{name (required), values (required list)})
#   computed : id (random token), targets (list of object{eni_id, port,
#              target_id, target_ip, target_name, target_status, target_type,
#              weight})
#
# Mocking the nested computed `targets` list directly is not possible on
# Terraform 1.11: override_data values yield a tuple which fails to convert to
# the framework "list of object" type ("expected object type, found tuple"),
# and tolist() is not allowed inside mock values. So `targets` is left
# unmocked (Terraform fills the synthesized empty value) and the assertions
# verify the query-input wiring, the nested filters typing and the id token,
# while the element-level target mapping is covered by the Go unit tests in the
# provider repository (tencentcloud/services/alb/data_source_tc_alb_p0_verify_test.go).
#
# The required-argument negative case is verified separately with
# `terraform validate` (see neg_target_group_id): a missing required argument
# aborts the run block and cannot be caught by expect_failures.

override_data {
  target = data.tencentcloud_alb_p0_verify.required_only
  values = {
    id              = "mock-p0-verify-token-required"
    target_group_id = "lbtg-8p2k9x1m"
  }
}

override_data {
  target = data.tencentcloud_alb_p0_verify.instance_filtered
  values = {
    id              = "mock-p0-verify-token-instance"
    target_group_id = "lbtg-3f7d5n2q"
    filters = [
      {
        name   = "TargetId"
        values = ["ins-6t2p9w4x", "ins-2k8v5n1d"]
      }
    ]
  }
}

override_data {
  target = data.tencentcloud_alb_p0_verify.multi_filtered
  values = {
    id              = "mock-p0-verify-token-multi"
    target_group_id = "lbtg-9d4s7m3c"
    filters = [
      {
        name   = "TargetIp"
        values = ["10.0.1.15"]
      },
      {
        name   = "tag:env"
        values = ["test"]
      }
    ]
  }
}

# plan_required_only: only the required target_group_id is set — the optional
# filters block must be omittable and the query input must survive plan.
run "plan_required_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_p0_verify.required_only.target_group_id == "lbtg-8p2k9x1m"
    error_message = "target_group_id should keep the configured query input"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.required_only.filters == null
    error_message = "omitted optional filters should stay null"
  }
}

# plan_with_filters: the nested object{name, values} query input must be
# accepted by the schema with its list-of-string values.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance_filtered.filters[0].name == "TargetId"
    error_message = "filters name should keep the configured value"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.instance_filtered.filters[0].values) == 2 && data.tencentcloud_alb_p0_verify.instance_filtered.filters[0].values[1] == "ins-2k8v5n1d"
    error_message = "filters values should keep both configured values in order"
  }
}

# plan_multi_filters: repeated filter elements must be accepted and keep order.
run "plan_multi_filters" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.multi_filtered.filters) == 2
    error_message = "two filter elements should be configured"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.multi_filtered.filters[1].name == "tag:env" && data.tencentcloud_alb_p0_verify.multi_filtered.filters[1].values[0] == "test"
    error_message = "second filter element should keep its name and values"
  }
}

# apply + override: the configuration is accepted by the provider, the state id
# and the outputs resolve.
run "query_required_only" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_p0_verify.required_only.id == "mock-p0-verify-token-required" && output.required_only_id == "mock-p0-verify-token-required"
    error_message = "computed id should be stored in state and exposed to outputs"
  }

  assert {
    condition     = output.required_only_target_group_id == "lbtg-8p2k9x1m"
    error_message = "target_group_id should round-trip into outputs"
  }
}

# apply with filters: config round-trip through state/outputs, per-instance id.
run "query_instance_filtered" {
  command = apply

  assert {
    condition     = output.instance_filtered_name == "TargetId" && length(output.instance_filtered_values) == 2
    error_message = "filters should round-trip through state into outputs"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance_filtered.id != data.tencentcloud_alb_p0_verify.required_only.id
    error_message = "each data source instance should get its own computed id token"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.instance_filtered.targets) == 0
    error_message = "unmocked targets should be an empty list in mock state"
  }
}

# apply with repeated filters: the multi-element query input survives to state.
run "query_multi_filters" {
  command = apply

  assert {
    condition     = length(output.multi_filtered_names) == 2 && output.multi_filtered_names[0] == "TargetIp" && output.multi_filtered_names[1] == "tag:env"
    error_message = "both filter names should round-trip in order"
  }

  assert {
    condition     = output.multi_filtered_second_values[0] == "test"
    error_message = "second filter values should round-trip"
  }
}
