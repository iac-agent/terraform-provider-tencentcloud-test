provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_alb_quota data source
# (DescribeQuota, alb v2025-10-30).
#
# DescribeQuota is a read-only query with no cloud-side side effects, so no
# resource is created or destroyed; the test only reads the real cloud
# response and asserts on it.
data "tencentcloud_alb_quota" "example" {
  quota_types    = var.quota_types
  display_fields = var.display_fields

  # Empty list is treated as "not set" by the provider, so account/region
  # level quotas are queried unless the user passes resource IDs.
  resource_ids = length(var.resource_ids) > 0 ? var.resource_ids : null
}
