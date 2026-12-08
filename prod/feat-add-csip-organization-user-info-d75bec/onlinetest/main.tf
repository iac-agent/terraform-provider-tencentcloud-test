provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Read-only online test for the tencentcloud_csip_organization_user_info data
# source (DescribeOrganizationUserInfo, CSIP 2022-11-21). Both blocks only
# query the real cloud of the executing account — nothing is created, so
# `terraform test` leaves no residue behind.
#
# The first block lists the organization users with a deterministic sort. The
# second block reuses the member id / nick name of the first entry returned by
# the real cloud to exercise the member_id input and the NickName exact-match
# filter; when the account has no organization users both derived values fall
# back to null and the query runs without them.

data "tencentcloud_csip_organization_user_info" "all" {
  order = "desc"
  by    = "AssetCount"
}

locals {
  all_data        = data.tencentcloud_csip_organization_user_info.all.data
  first_member_id = length(local.all_data) > 0 ? (local.all_data[0].member_id != "" ? local.all_data[0].member_id : null) : null
  first_nick_name = length(local.all_data) > 0 ? (local.all_data[0].nick_name != "" ? local.all_data[0].nick_name : null) : null
}

data "tencentcloud_csip_organization_user_info" "filtered" {
  member_id         = local.first_member_id != null ? [local.first_member_id] : null
  not_support_cloud = true
  start_time        = "2025-01-01 00:00:00"
  end_time          = "2025-12-31 23:59:59"

  filters = local.first_nick_name != null ? [
    {
      name          = "NickName"
      values        = [local.first_nick_name]
      operator_type = 7
    },
  ] : null
}
