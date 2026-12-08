provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

data "tencentcloud_csip_organization_user_info" "all" {
  order = "desc"
  by    = "AssetCount"
}

data "tencentcloud_csip_organization_user_info" "filtered" {
  member_id        = ["mem-10000001"]
  not_support_cloud = true
  start_time       = "2025-01-01 00:00:00"
  end_time         = "2025-12-31 23:59:59"

  filters = [
    {
      name          = "NickName"
      values        = ["ops-team"]
      operator_type = 7
    }
  ]
}
