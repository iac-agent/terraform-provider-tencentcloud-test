# Mock tests for the tencentcloud_alb_quota data source
# (DescribeQuota, ALB v2025-10-30, resource_type=datasource).
#
# Schema (authoritative):
#   required  quota_types    (list of string)
#   optional  display_fields (list of string)
#   optional  resource_ids   (list of string)
#   computed  id             (random token, JSON resource_id = fwHelper.BuildToken())
#   computed  quotas         (list of object{quota_type, limit, used, available, resource_id})
#
# In mock mode the provider Read is not executed; override_data supplies the
# values. Note: Terraform's override_data cannot construct a list-of-object
# value for a framework ListNestedAttribute ("expected object type, found
# tuple"), so the computed `quotas` list is left unmocked (empty) in mock
# state. Per-element mapping is covered by the provider's Go unit tests
# (data_source_tc_alb_quota_test.go). The test value here is (a) the provider
# schema accepting the plan-time configuration (required / optional list of
# string typing), (b) the configured query inputs round-tripping through state
# and outputs, and (c) references to the computed attributes resolving.

override_data {
  target = data.tencentcloud_alb_quota.required_only
  values = {
    id          = "mock-alb-quota-token-a"
    quota_types = ["alb_quota_loadbalancers_num", "alb_quota_targetgroups_num"]
  }
}

override_data {
  target = data.tencentcloud_alb_quota.with_filters
  values = {
    id             = "mock-alb-quota-token-b"
    quota_types    = ["alb_quota_loadbalancer_listeners_num"]
    display_fields = ["used", "available"]
    resource_ids   = ["alb-e5f6g7h8"]
  }
}

# Required argument only: optional display_fields / resource_ids must be
# omittable and accepted by the provider schema at plan time.
run "plan_required_only" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_alb_quota.required_only.quota_types) == 2 && data.tencentcloud_alb_quota.required_only.quota_types[0] == "alb_quota_loadbalancers_num"
    error_message = "quota_types should keep the configured query input in order"
  }

  assert {
    condition     = data.tencentcloud_alb_quota.required_only.display_fields == null && data.tencentcloud_alb_quota.required_only.resource_ids == null
    error_message = "omitted optional arguments should stay null"
  }
}

# Optional filters supplied: list-of-string typing must be accepted by schema.
run "plan_with_filters" {
  command = plan

  assert {
    condition     = length(data.tencentcloud_alb_quota.with_filters.display_fields) == 2 && data.tencentcloud_alb_quota.with_filters.display_fields[1] == "available"
    error_message = "display_fields should keep both configured values in order"
  }

  assert {
    condition     = data.tencentcloud_alb_quota.with_filters.resource_ids[0] == "alb-e5f6g7h8"
    error_message = "resource_ids should keep the configured resource id"
  }
}

# apply + override: configuration accepted, inputs round-trip into state and
# outputs, computed attributes resolve.
run "query_quotas_required_only" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_quota.required_only.id == "mock-alb-quota-token-a" && output.required_only_id == "mock-alb-quota-token-a"
    error_message = "computed id token should be exposed to state and outputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_quota.required_only.quota_types) == 2 && data.tencentcloud_alb_quota.required_only.quota_types[1] == "alb_quota_targetgroups_num"
    error_message = "quota_types should round-trip through state"
  }

  assert {
    condition     = length(data.tencentcloud_alb_quota.required_only.quotas) == 0
    error_message = "unmocked quotas should be an empty list in mock state"
  }
}

run "query_quotas_with_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_quota.with_filters.id == "mock-alb-quota-token-b" && data.tencentcloud_alb_quota.with_filters.id != data.tencentcloud_alb_quota.required_only.id
    error_message = "the filtered instance should get its own computed id token"
  }

  assert {
    condition     = length(output.with_filters_resource_ids) == 1 && output.with_filters_resource_ids[0] == "alb-e5f6g7h8"
    error_message = "resource_ids should round-trip through state into outputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_quota.with_filters.display_fields) == 2 && data.tencentcloud_alb_quota.with_filters.display_fields[0] == "used" && data.tencentcloud_alb_quota.with_filters.display_fields[1] == "available"
    error_message = "display_fields should round-trip through state"
  }
}
