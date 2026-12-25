provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Account AppID of the executing credentials: used as the default (and only)
# target AppID so no literal / pre-existing account value is committed to the
# repository. Users may override it through var.target_app_ids.
data "tencentcloud_user_info" "this" {}

locals {
  target_app_ids = length(var.target_app_ids) > 0 ? var.target_app_ids : [tonumber(data.tencentcloud_user_info.this.app_id)]
}

# CSIP account-level log analysis access sync configuration
# (SyncLogAnalysisAccessConfig for Create/Update, DescribeLogAnalysisAccessSyncList
# for Read, csip v20221121). Form-B config resource: the write API carries no
# locator, so the state id is an opaque provider-minted token and Delete is a
# no-op (the account-level configuration is not reset on the cloud side).
resource "tencentcloud_csip_sync_log_analysis_access_config" "example" {
  sync_mode      = var.sync_mode
  target_app_ids = local.target_app_ids
}

output "config_id" {
  description = "Provider-minted opaque id of the log analysis access sync configuration."
  value       = tencentcloud_csip_sync_log_analysis_access_config.example.id
}

output "config_sync_mode" {
  description = "Sync mode read back from the resource state."
  value       = tencentcloud_csip_sync_log_analysis_access_config.example.sync_mode
}

output "config_target_app_ids" {
  description = "Target AppIDs read back from the resource state."
  value       = tencentcloud_csip_sync_log_analysis_access_config.example.target_app_ids
}

output "config_member_id" {
  description = "Optional member id list read back from the resource state (null when omitted)."
  value       = tencentcloud_csip_sync_log_analysis_access_config.example.member_id
}

output "account_app_id" {
  description = "AppID of the account that owns the executing credentials."
  value       = data.tencentcloud_user_info.this.app_id
}
