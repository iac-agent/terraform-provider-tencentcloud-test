provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for tencentcloud_csip_log_analysis_store_region
# (DescribeLogAnalysisStoreRegion read + ModifyLogAnalysisStoreRegion write,
# csip v20221121, framework config form B: account-level singleton).
#
# The write API carries no unique-instance locator, so the state id is an
# opaque provider-minted token (fwHelper.BuildToken()); Create and Update
# share the ModifyLogAnalysisStoreRegion write path. Destroying this resource
# only removes it from state — the cloud-side configuration stays at the last
# applied value — so `terraform test` leaves NO cloud resources behind.
#
# The optional member_id scope is intentionally NOT set online: it is only
# meaningful for group accounts and requires real member ids; a fake value
# would fail the real cloud call. It is covered by the mock tests instead.
resource "tencentcloud_csip_log_analysis_store_region" "example" {
  store_region      = var.store_region
  clean_history_log = var.clean_history_log
}

output "log_analysis_store_region_config_id" {
  description = "Opaque state id of the log analysis store region configuration (provider-minted, no cloud-side meaning)."
  value       = tencentcloud_csip_log_analysis_store_region.example.id
}

output "log_analysis_store_region" {
  description = "Storage region currently held in state for the configuration."
  value       = tencentcloud_csip_log_analysis_store_region.example.store_region
}
