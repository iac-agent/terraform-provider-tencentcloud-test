# Online tests for the tencentcloud_cetcd_quota data source
# (DescribeEtcdQuota, cetcd v2022-03-25).
#
# No override_data / mock values are used: the run block applies the data block
# against the real cloud API and asserts the actual DescribeEtcdQuota response.
# The API takes no request parameters and is a pure read, so a single run covers
# the Read path: generated state id and the quota_limit mapping.

run "query_etcd_quota" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_quota.all.id != ""
    error_message = "data source id should be a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_cetcd_quota.all.quota_limit != null && data.tencentcloud_cetcd_quota.all.quota_limit > 0
    error_message = "DescribeEtcdQuota should return a positive QuotaLimit from the real cloud"
  }

  assert {
    condition     = can(tonumber(data.tencentcloud_cetcd_quota.all.quota_limit))
    error_message = "quota_limit should be exposed as a number"
  }
}
