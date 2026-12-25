provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal tencentcloud_csip_sync_log_analysis_access_config: only the Required
# arguments sync_mode (int) and target_app_ids (list of int). member_id is
# Optional and must be accepted as omitted by the provider schema.
resource "tencentcloud_csip_sync_log_analysis_access_config" "minimal" {
  sync_mode      = 1
  target_app_ids = [1300000001]
}

# Full tencentcloud_csip_sync_log_analysis_access_config exercising the whole
# schema surface: the Optional member_id list of strings.
resource "tencentcloud_csip_sync_log_analysis_access_config" "full" {
  sync_mode      = 2
  target_app_ids = [1300000001, 1300000002]
  member_id      = ["mem-12345", "mem-67890"]
}
