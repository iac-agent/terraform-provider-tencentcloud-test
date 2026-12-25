provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_csip_sync_log_analysis_access_config" "missing_sync_mode" {
  target_app_ids = [1300000001]
}
