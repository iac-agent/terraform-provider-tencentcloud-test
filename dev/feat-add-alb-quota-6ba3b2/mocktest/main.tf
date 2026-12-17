provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_quota maps DescribeQuota (ALB v2025-10-30, read-only).
# Required query input: quota_types. Optional: display_fields, resource_ids.
# Computed outputs: id (random token) and quotas (list of object with
# quota_type / limit / used / available / resource_id).

# Required argument only: display_fields and resource_ids must be omittable.
data "tencentcloud_alb_quota" "required_only" {
  quota_types = ["alb_quota_loadbalancers_num", "alb_quota_targetgroups_num"]
}

# Same data source with the optional display_fields and resource_ids filters.
data "tencentcloud_alb_quota" "with_filters" {
  quota_types    = ["alb_quota_loadbalancer_listeners_num"]
  display_fields = ["used", "available"]
  resource_ids   = ["alb-e5f6g7h8"]
}

output "required_only_id" {
  value = data.tencentcloud_alb_quota.required_only.id
}

output "required_only_quotas" {
  value = data.tencentcloud_alb_quota.required_only.quotas
}

output "with_filters_resource_ids" {
  value = data.tencentcloud_alb_quota.with_filters.resource_ids
}

output "with_filters_quotas" {
  value = data.tencentcloud_alb_quota.with_filters.quotas
}
