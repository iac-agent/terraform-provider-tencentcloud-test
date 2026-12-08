provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# tencentcloud_alb_p0_verify (ALB v2025-10-30, DescribeTargetGroupTargets)
#
# Read-only data source: it only queries the backend services of an existing
# target group, so nothing is created, modified or destroyed by these blocks and
# the referenced target group is never touched. All assertions in tests/ run
# against the real cloud response (no override_data / mock blocks).
# ==============================================================================

locals {
  # filter values are supplied as one comma separated string (TF_VAR friendly)
  # and turned into the list the provider schema expects.
  filter_values = [for v in split(",", var.filter_values) : trimspace(v) if trimspace(v) != ""]
}

# Unfiltered query: required target_group_id only. The provider pages through
# the whole result set internally (MaxResults/NextToken), so `targets` holds
# every backend service of the group.
data "tencentcloud_alb_p0_verify" "all" {
  target_group_id = var.target_group_id
}

# Filtered query: same target group plus the optional `filters` block, to cover
# the nested name/values query-input mapping against the real API.
data "tencentcloud_alb_p0_verify" "filtered" {
  target_group_id = var.target_group_id

  filters = [
    {
      name   = var.filter_name
      values = local.filter_values
    },
  ]
}

output "all_target_count" {
  description = "Number of backend services returned by the unfiltered DescribeTargetGroupTargets page-through."
  value       = length(data.tencentcloud_alb_p0_verify.all.targets)
}

output "filtered_target_count" {
  description = "Number of backend services returned by the filtered query."
  value       = length(data.tencentcloud_alb_p0_verify.filtered.targets)
}
