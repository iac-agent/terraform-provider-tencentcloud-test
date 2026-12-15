# Mock tests for the tencentcloud_cetcd_available_versions data source
# (DescribeEtcdAvailableVersions, cetcd v20220325).
#
# The request has no parameters and response fields are all Computed
# (versions[].name / versions[].version / versions[].remark + id). In override
# mode terraform generates the mock id and does not execute the provider Read,
# and override_data cannot build a list-of-object value for a framework
# ListNestedAttribute, so versions stays an empty list here. Field mapping is
# covered by Go unit tests in the provider repository.

override_data {
  target = data.tencentcloud_cetcd_available_versions.all
  values = {}
}

run "plan_no_args" {
  command = plan
}

run "apply_query_versions" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_available_versions.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = can(regex("^[a-z0-9]{8,}$", data.tencentcloud_cetcd_available_versions.all.id))
    error_message = "data source id should look like a generated alphanumeric token"
  }

  assert {
    condition     = length(data.tencentcloud_cetcd_available_versions.all.versions) == 0
    error_message = "versions should be an empty list under override_data (list-of-object not mockable)"
  }
}
