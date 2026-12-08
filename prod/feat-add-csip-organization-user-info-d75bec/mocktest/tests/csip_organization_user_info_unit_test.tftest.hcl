# Mock tests for the tencentcloud_csip_organization_user_info data source
# (DescribeOrganizationUserInfo, CSIP v2022-11-21).
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected
# object type, found tuple", and function calls such as tolist are not allowed
# inside override_data), so the computed lists data / join_type_lst /
# cloud_type_lst are not mocked explicitly and stay empty. The scalar
# attributes (id and the query inputs) are asserted directly, and the list
# element mapping is covered by Go unit tests in the provider repository.

override_data {
  target = data.tencentcloud_csip_organization_user_info.all
  values = {
    id    = "mock-org-user-info-all"
    order = "desc"
    by    = "AssetCount"
  }
}

override_data {
  target = data.tencentcloud_csip_organization_user_info.filtered
  values = {
    id                = "mock-org-user-info-filtered"
    member_id         = ["mem-10000001"]
    not_support_cloud = true
    start_time        = "2025-01-01 00:00:00"
    end_time          = "2025-12-31 23:59:59"
  }
}

run "query_all_organization_users" {
  command = apply

  assert {
    condition     = data.tencentcloud_csip_organization_user_info.all.id == "mock-org-user-info-all"
    error_message = "data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_csip_organization_user_info.all.order == "desc" && data.tencentcloud_csip_organization_user_info.all.by == "AssetCount"
    error_message = "order / by should keep the configured sort options"
  }

  assert {
    condition     = length(data.tencentcloud_csip_organization_user_info.all.data) == 0
    error_message = "data should be an empty list when not mockable"
  }
}

run "query_filtered_organization_users" {
  command = apply

  assert {
    condition     = data.tencentcloud_csip_organization_user_info.filtered.id == "mock-org-user-info-filtered"
    error_message = "filtered data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_csip_organization_user_info.filtered.member_id == tolist(["mem-10000001"])
    error_message = "member_id should keep the configured member list"
  }

  assert {
    condition = data.tencentcloud_csip_organization_user_info.filtered.filters[0].name == "NickName" && data.tencentcloud_csip_organization_user_info.filtered.filters[0].values == tolist(["ops-team"]) && data.tencentcloud_csip_organization_user_info.filtered.filters[0].operator_type == 7
    error_message = "filters should keep the configured name / values / operator_type"
  }

  assert {
    condition     = data.tencentcloud_csip_organization_user_info.filtered.not_support_cloud == true && data.tencentcloud_csip_organization_user_info.filtered.start_time == "2025-01-01 00:00:00" && data.tencentcloud_csip_organization_user_info.filtered.end_time == "2025-12-31 23:59:59"
    error_message = "not_support_cloud / start_time / end_time should keep the configured query options"
  }
}
