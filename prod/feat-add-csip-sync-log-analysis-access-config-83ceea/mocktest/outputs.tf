output "minimal_config_id" {
  description = "Provider-minted opaque id of the minimal configuration."
  value       = tencentcloud_csip_sync_log_analysis_access_config.minimal.id
}

output "full_config_id" {
  description = "Provider-minted opaque id of the full configuration."
  value       = tencentcloud_csip_sync_log_analysis_access_config.full.id
}

output "full_config_sync_mode" {
  description = "Sync mode of the full configuration."
  value       = tencentcloud_csip_sync_log_analysis_access_config.full.sync_mode
}
