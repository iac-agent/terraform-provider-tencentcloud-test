provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

# Target added to a target group with an explicit weight: the bind API
# (AddTargetsToTargetGroup) carries TargetGroupId + Targets(TargetIp, Port,
# Weight).
resource "tencentcloud_alb_target_group_target" "with_weight" {
  target_group_id = "lbtg-0zrnc9qa"
  target_ip       = "10.0.0.1"
  port            = 80
  weight          = 20
}

# Target added without a weight: the bind API defaults it to 10, so the
# Optional+Computed weight is adopted from the DescribeTargetGroupTargets
# read-back.
resource "tencentcloud_alb_target_group_target" "default_weight" {
  target_group_id = "lbtg-0zrnc9qa"
  target_ip       = "10.0.0.2"
  port            = 8080
}
