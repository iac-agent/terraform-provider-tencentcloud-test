provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# The data source under test is tencentcloud_alb_target_groups
# (DescribeTargetGroups, ALB v2025-10-30).
#
# Three usages are covered:
#   - all      : no query input at all (pure list query)
#   - filtered : filters by TargetGroupName / Protocol
#   - by_ids   : query by an explicit target_group_ids list
# ==============================================================================

data "tencentcloud_alb_target_groups" "all" {}

data "tencentcloud_alb_target_groups" "filtered" {
  filters = [
    {
      name   = "TargetGroupName"
      values = ["tf-mock-tg"]
    },
    {
      name   = "Protocol"
      values = ["HTTP"]
    }
  ]
}

data "tencentcloud_alb_target_groups" "by_ids" {
  target_group_ids = ["lbtg-0zrnc9qa", "lbtg-0zrnc9qb"]
}
