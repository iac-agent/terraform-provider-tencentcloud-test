provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

data "tencentcloud_cetcd_quota" "example" {}

output "quota_limit" {
  value = data.tencentcloud_cetcd_quota.example.quota_limit
}

output "quota_id" {
  value = data.tencentcloud_cetcd_quota.example.id
}
