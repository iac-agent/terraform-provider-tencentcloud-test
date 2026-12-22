provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_alb_target_group_target
# (AddTargetsToTargetGroup / ModifyTargetsInTargetGroup / RemoveTargetsFromTargetGroup,
#  alb v20251030).
#
# Schema per the authoritative resource data:
#   target_group_id string  Required, RequiresReplace (lbtg-xxxxxxxx)
#   target_ip       string  Required, RequiresReplace
#   port            int     Required, RequiresReplace (1-65535)
#   weight          int     Optional+Computed (0-100, default 10)
#   id              string  Computed (<target_group_id>#<target_ip>#<port>)
# Mock tests never reach the real cloud API.
# ==============================================================================

# Minimal configuration: only the three Required attributes.
resource "tencentcloud_alb_target_group_target" "minimal" {
  target_group_id = "lbtg-mock001"
  target_ip       = "172.16.0.10"
  port            = 8080
}

# Full configuration: Required attributes plus the Optional weight.
resource "tencentcloud_alb_target_group_target" "full" {
  target_group_id = "lbtg-mock002"
  target_ip       = "172.16.0.20"
  port            = 443
  weight          = 30
}

output "minimal_id" {
  value = tencentcloud_alb_target_group_target.minimal.id
}

output "full_id" {
  value = tencentcloud_alb_target_group_target.full.id
}

output "full_weight" {
  value = tencentcloud_alb_target_group_target.full.weight
}
