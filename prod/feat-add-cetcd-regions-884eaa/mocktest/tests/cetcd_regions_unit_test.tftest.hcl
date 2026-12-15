# Mock tests for the tencentcloud_cetcd_regions data source
# (DescribeEtcdRegions, cetcd v20220325).
#
# The request has no parameters; all response fields are Computed
# (regions[].region_name / region_id / status / feature_gates / alias / remark
# plus a generated id). In override mode terraform generates the mock id and
# does not execute the provider Read, so the plan run validates the schema
# acceptance of the empty configuration and the apply run validates that the
# data source resolves with a non-empty id.

override_data {
  target = data.tencentcloud_cetcd_regions.all
  values = {}
}

run "plan_no_args" {
  command = plan

  assert {
    condition     = can(data.tencentcloud_cetcd_regions.all.id)
    error_message = "id attribute should exist on the data source schema"
  }
}

run "apply_query_regions" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_regions.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = can(regex("^[a-z0-9]{8,}$", data.tencentcloud_cetcd_regions.all.id))
    error_message = "data source id should look like a generated alphanumeric token"
  }
}
