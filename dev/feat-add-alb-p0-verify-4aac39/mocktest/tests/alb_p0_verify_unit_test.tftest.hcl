# Mock tests for the tencentcloud_alb_p0_verify data source
# (DescribeTargetGroupTargets, ALB v2025-10-30).
#
# The data source takes a required target_group_id plus an optional
# filters block, and returns a computed targets list (framework
# ListNestedAttribute) plus a random-token id.
#
# Mocking the nested targets list directly is not possible on Terraform 1.11:
# override_data values yield a tuple which fails to convert to the framework
# "list of object" type ("expected object type, found tuple"), and tolist()
# is not supported in mock values either. So targets stays unmocked (filld
# with the synthesized empty value) and the assertions verify the query-input
# wiring / id token, while the element-level target mapping is covered by the
# Go unit tests in the provider repository
# (tencentcloud/services/alb/data_source_tc_alb_p0_verify_test.go).
#
# The required-argument negative case is verified separately with
# `terraform validate` (see neg_target_group_id), because a missing required
# argument aborts the run block and cannot be caught by expect_failures.

override_data {
  target = data.tencentcloud_alb_p0_verify.instance
  values = {
    id              = "mock-p0-verify-instance"
    target_group_id = "lbtg-8p2k9x1m"
  }
}

override_data {
  target = data.tencentcloud_alb_p0_verify.ip_filtered
  values = {
    id              = "mock-p0-verify-ip-filtered"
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
    error_message = "target_group_id should keep the configured value"
  }
}

# Optional filters block supplied: the nested name/values mapping must be
# accepted by the schema.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_alb_p0_verify.ip_filtered.target_group_id == "lbtg-3f7d5n2q"
    error_message = "target_group_id should keep the configured value"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].name == "TargetIp" && length(data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].values) == 2
    error_message = "filters block should keep its name and its two values"
  }
}

run "query_targets_by_target_group" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance.id == "mock-p0-verify-instance"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.instance.target_group_id == "lbtg-8p2k9x1m"
    error_message = "target_group_id should keep the configured query input"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.instance.targets) == 0
    error_message = "unmocked targets should be an empty list in mock state"
  }
}

run "query_targets_with_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_p0_verify.ip_filtered.id == "mock-p0-verify-ip-filtered" && data.tencentcloud_alb_p0_verify.ip_filtered.id != data.tencentcloud_alb_p0_verify.instance.id
    error_message = "the filtered instance should get its own mocked id token"
  }

  assert {
    condition     = data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].name == "TargetIp" && data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].values[0] == "10.0.1.15"
    error_message = "filters should round-trip name and values through state"
  }

  assert {
    condition     = length(data.tencentcloud_alb_p0_verify.ip_filtered.targets) == 0
    error_message = "unmocked targets should be an empty list in mock state"
  }
}
