provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: required fields plus the optional member_id scope.
resource "tencentcloud_csip_log_analysis_store_region" "full" {
  store_region      = "ap-guangzhou"
  clean_history_log = true
  member_id         = ["member-mock-100001", "member-mock-100002"]
}

# Minimal configuration: only the two required write fields.
resource "tencentcloud_csip_log_analysis_store_region" "minimal" {
  store_region      = "ap-shanghai"
  clean_history_log = false
}
