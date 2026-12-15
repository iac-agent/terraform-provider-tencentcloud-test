# Online tests for the tencentcloud_cetcd_regions data source
# (DescribeEtcdRegions, cetcd v2022-03-25).
#
# No override_data / mock values are used: the run block applies the data block
# against the real cloud API and asserts the actual DescribeEtcdRegions
# response. The API takes no request parameters and is a pure read, so a single
# run covers the query path and the Regions element mapping.

run "query_regions" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_regions.all.id != ""
    error_message = "data source id should be a non-empty random token"
  }

  assert {
    condition     = length(data.tencentcloud_cetcd_regions.all.regions) > 0
    error_message = "DescribeEtcdRegions should return at least one supported etcd region from the real cloud"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_regions.all.regions :
      can(item.region_name) && can(item.region_id) && can(item.status) &&
      can(item.feature_gates) && can(item.alias) && can(item.remark)
    ])
    error_message = "every region item should expose the full attribute set: region_name, region_id, status, feature_gates, alias, remark"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_regions.all.regions :
      item.region_id != null
    ])
    error_message = "every region item should carry a non-null region_id"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_regions.all.regions :
      item.region_name != null && item.region_name != ""
    ])
    error_message = "every region item should carry a non-empty region_name string"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_regions.all.regions :
      item.status != null && item.status != ""
    ])
    error_message = "every region item should carry a non-empty status string"
  }
}
