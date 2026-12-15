# Online tests for the tencentcloud_cetcd_available_versions data source
# (DescribeEtcdAvailableVersions, cetcd v2022-03-25).
#
# No override_data / mock values are used: the run block applies the data block
# against the real cloud API and asserts the actual DescribeEtcdAvailableVersions
# response. The API takes no request parameters and is a pure read, so a single
# run covers the query path and the Versions element mapping.

run "query_available_versions" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_cetcd_available_versions.all.versions) > 0
    error_message = "DescribeEtcdAvailableVersions should return at least one etcd version from the real cloud"
  }

  assert {
    condition     = data.tencentcloud_cetcd_available_versions.all.id != ""
    error_message = "data source id should be a non-empty random token"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_available_versions.all.versions :
      can(item.name) && can(item.version) && can(item.remark)
    ])
    error_message = "every available version item should expose the full attribute set: name, version, remark"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_available_versions.all.versions :
      item.version != null && item.version != ""
    ])
    error_message = "every available version item should carry a non-empty version string"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_available_versions.all.versions :
      item.name != null && item.name != ""
    ])
    error_message = "every available version item should carry a non-empty name string"
  }
}
