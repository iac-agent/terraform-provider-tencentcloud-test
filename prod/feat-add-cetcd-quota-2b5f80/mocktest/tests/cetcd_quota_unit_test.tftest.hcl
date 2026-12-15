# Mock tests for the tencentcloud_cetcd_quota data source
# (DescribeEtcdQuota, cetcd v20220325; no request parameters, outputs quota_limit and id).

override_data {
  target = data.tencentcloud_cetcd_quota.example
  values = {
    id          = "mock-quota-token-0001"
    quota_limit = 20
  }
}

run "plan_quota_no_inputs" {
  command = plan
}

run "read_quota_apply" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_cetcd_quota.example.id) > 0
    error_message = "data source id should be a non-empty token"
  }

  assert {
    condition     = data.tencentcloud_cetcd_quota.example.quota_limit == 20
    error_message = "quota_limit should be exposed as a number matching the mocked value"
  }

  assert {
    condition     = output.quota_limit == 20 && length(output.quota_id) > 0
    error_message = "outputs should resolve from the data source attributes"
  }
}
