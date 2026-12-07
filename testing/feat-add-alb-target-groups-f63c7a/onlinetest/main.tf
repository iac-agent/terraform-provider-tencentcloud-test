provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# tencentcloud_alb_target_groups is a READ-ONLY data source for
# DescribeTargetGroups (ALB v2025-10-30). This configuration creates nothing, so
# `terraform test` has nothing to destroy and cannot leave any residue in the
# account.
#
# The target group under test cannot be managed by this provider yet, so its id
# is injected as a variable; only the *query* is exercised here — the target
# group itself is never created, modified or deleted. The other query inputs
# (TargetGroupName / VpcId / Protocol filters) are derived from the real cloud
# response of the by-id read below, so no additional business parameter is
# needed.
# ==============================================================================

locals {
  # The target group read back by the target_group_ids query in
  # data.tencentcloud_alb_target_groups.by_ids (null when the API returned
  # nothing for that id).
  by_id_target_group = try(data.tencentcloud_alb_target_groups.by_ids.target_groups[0], null)

  by_id_target_group_name = try(local.by_id_target_group.target_group_name, null)
  by_id_target_type       = try(local.by_id_target_group.target_type, null)
  by_id_protocol          = try(local.by_id_target_group.protocol, null)
  by_id_vpc_id            = try(local.by_id_target_group.vpc_id, null)

  # Filter values derived from that real read-back.
  #
  # A target group name defaults to the target group id, so falling back to the
  # id keeps the TargetGroupName filter meaningful even for an unnamed group.
  # The VPC fallback is an obviously non-existent id: if the by-id read came
  # back empty the two VPC-filtered reads then simply return an empty list
  # instead of failing on a null filter value (the assertions report the real
  # problem).
  queried_target_group_name = coalesce(local.by_id_target_group_name, var.target_group_id)
  queried_vpc_id            = coalesce(local.by_id_vpc_id, "vpc-00000000")
}

# 1) Pure list query: no query input at all. The provider pages through
#    NextToken internally, so the result is the complete target group list.
data "tencentcloud_alb_target_groups" "all" {}

# 2) Exact-id lookup through the target_group_ids query input.
data "tencentcloud_alb_target_groups" "by_ids" {
  target_group_ids = [var.target_group_id]
}

# 3) TargetGroupName filter, using the name of the target group read back above.
data "tencentcloud_alb_target_groups" "filtered_by_name" {
  filters = [
    {
      name   = "TargetGroupName"
      values = [local.queried_target_group_name]
    }
  ]
}

# 4) VpcId filter: a server-side filter on the VPC of the target group read back
#    above.
data "tencentcloud_alb_target_groups" "filtered_by_vpc" {
  filters = [
    {
      name   = "VpcId"
      values = [local.queried_vpc_id]
    }
  ]
}

# 5) Two combined filters (VpcId + Protocol): the result set must satisfy both.
data "tencentcloud_alb_target_groups" "filtered_by_vpc_and_protocol" {
  filters = [
    {
      name   = "VpcId"
      values = [local.queried_vpc_id]
    },
    {
      name   = "Protocol"
      values = [var.filter_protocol]
    }
  ]
}

output "all_target_group_ids" {
  description = "Target group ids returned by the unfiltered read of DescribeTargetGroups."
  value       = [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_group_id]
}

output "queried_target_group_id" {
  description = "Target group id returned by the target_group_ids lookup (empty when nothing came back)."
  value       = try(data.tencentcloud_alb_target_groups.by_ids.target_groups[0].target_group_id, "")
}

output "queried_target_group_name" {
  description = "Target group name returned by the target_group_ids lookup (empty when nothing came back)."
  value       = try(data.tencentcloud_alb_target_groups.by_ids.target_groups[0].target_group_name, "")
}

output "queried_target_group_vpc_id" {
  description = "VPC id returned by the target_group_ids lookup (empty when nothing came back)."
  value       = try(data.tencentcloud_alb_target_groups.by_ids.target_groups[0].vpc_id, "")
}

output "queried_target_group_protocol" {
  description = "Backend service protocol returned by the target_group_ids lookup (empty when nothing came back)."
  value       = try(data.tencentcloud_alb_target_groups.by_ids.target_groups[0].protocol, "")
}
