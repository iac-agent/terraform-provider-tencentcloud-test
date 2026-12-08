# Online test for the tencentcloud_csip_organization_user_info data source
# (DescribeOrganizationUserInfo, CSIP 2022-11-21). No mock override is used:
# the data sources are queried against the real cloud of the executing
# account. Both blocks are read-only, so `terraform test` creates nothing and
# leaves no residue.
#
# A fresh non-organization account may legitimately return an empty user list,
# therefore the item-level asserts are written with `alltrue([... for ...])`
# (which holds for an empty list) and the member-derived asserts are guarded
# with `local.first_member_id == null ||` / `local.first_nick_name == null ||`
# so they only reject malformed answers returned by the cloud.

run "query_all_organization_users" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_csip_organization_user_info.all.id != ""
    error_message = "data source id should be a non-empty random token, got: ${data.tencentcloud_csip_organization_user_info.all.id}"
  }

  # --- query inputs are kept in state ---
  assert {
    condition     = data.tencentcloud_csip_organization_user_info.all.order == "desc" && data.tencentcloud_csip_organization_user_info.all.by == "AssetCount"
    error_message = "order / by should keep the configured sort options"
  }

  # --- every organization user item returned by the cloud is well-formed ---
  assert {
    condition     = alltrue([for u in data.tencentcloud_csip_organization_user_info.all.data : u.uin != ""])
    error_message = "each organization user should carry a non-empty uin"
  }

  assert {
    condition = alltrue([for u in data.tencentcloud_csip_organization_user_info.all.data : u.asset_count == null || u.asset_count >= 0]) && alltrue([for u in data.tencentcloud_csip_organization_user_info.all.data : u.risk_count == null || u.risk_count >= 0]) && alltrue([for u in data.tencentcloud_csip_organization_user_info.all.data : u.attack_count == null || u.attack_count >= 0])
    error_message = "each organization user should carry non-negative asset_count / risk_count / attack_count"
  }

  assert {
    condition     = alltrue([for u in data.tencentcloud_csip_organization_user_info.all.data : u.enable == null || u.enable == 0 || u.enable == 1])
    error_message = "each organization user should carry enable of 0 or 1"
  }

  assert {
    condition     = alltrue([for u in data.tencentcloud_csip_organization_user_info.all.data : u.cloud_type == null || u.cloud_type == 0 || u.cloud_type == 1])
    error_message = "each organization user should carry cloud_type of 0 (Tencent Cloud) or 1 (AWS)"
  }
}

run "query_filtered_organization_users" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_csip_organization_user_info.filtered.id != ""
    error_message = "filtered data source id should be a non-empty random token, got: ${data.tencentcloud_csip_organization_user_info.filtered.id}"
  }

  # --- query inputs are kept in state ---
  assert {
    condition     = data.tencentcloud_csip_organization_user_info.filtered.not_support_cloud == true && data.tencentcloud_csip_organization_user_info.filtered.start_time == "2025-01-01 00:00:00" && data.tencentcloud_csip_organization_user_info.filtered.end_time == "2025-12-31 23:59:59"
    error_message = "not_support_cloud / start_time / end_time should keep the configured query options"
  }

  # --- the member_id taken from the unfiltered read is sent and kept in state ---
  assert {
    condition     = local.first_member_id == null || data.tencentcloud_csip_organization_user_info.filtered.member_id == tolist([local.first_member_id])
    error_message = "filtered member_id should keep the member id taken from the unfiltered read"
  }

  # --- the NickName exact-match filter built from the same entry is sent and kept in state ---
  assert {
    condition     = local.first_nick_name == null || length(data.tencentcloud_csip_organization_user_info.filtered.filters) == 1
    error_message = "filtered filters should contain the single NickName filter"
  }

  assert {
    condition = local.first_nick_name == null || (data.tencentcloud_csip_organization_user_info.filtered.filters[0].name == "NickName" && data.tencentcloud_csip_organization_user_info.filtered.filters[0].values == tolist([local.first_nick_name]) && data.tencentcloud_csip_organization_user_info.filtered.filters[0].operator_type == 7)
    error_message = "filtered filters[0] should keep the configured name / values / operator_type"
  }

  # --- the filtered read returns the member that was used as the filter ---
  assert {
    condition     = local.first_member_id == null || anytrue([for u in data.tencentcloud_csip_organization_user_info.filtered.data : u.member_id == local.first_member_id])
    error_message = "the filtered read should return the member that was used as the member_id filter"
  }

  # --- every filtered organization user item is well-formed ---
  assert {
    condition     = alltrue([for u in data.tencentcloud_csip_organization_user_info.filtered.data : u.uin != ""])
    error_message = "each filtered organization user should carry a non-empty uin"
  }

  assert {
    condition     = alltrue([for u in data.tencentcloud_csip_organization_user_info.filtered.data : u.asset_count == null || u.asset_count >= 0])
    error_message = "each filtered organization user should carry a non-negative asset_count"
  }
}
