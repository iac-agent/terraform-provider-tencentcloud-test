provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_alb_load_balancer_bandwidth_package_attachment
# (AssociateBandwidthPackageWithLoadBalancer / DescribeLoadBalancerDetail /
#  DisassociateBandwidthPackageFromLoadBalancer, alb v20251030).
#
# Schema per the authoritative resource data:
#   load_balancer_id     string  Required (alb-xxxxxxxx), RequiresReplace
#   bandwidth_package_id string  Required (bwp-xxxxxxxx), RequiresReplace
#   id                   string  Computed (<load_balancer_id>#<bandwidth_package_id>)
#   timeouts             block   Optional (create / delete)
# Mock tests never reach the real cloud API.
# ==============================================================================

# Minimal configuration: only the two Required identifiers.
resource "tencentcloud_alb_load_balancer_bandwidth_package_attachment" "minimal" {
  load_balancer_id     = "alb-mock0001"
  bandwidth_package_id = "bwp-mock0001"
}

# Full configuration: Required attributes plus the Optional timeouts block.
resource "tencentcloud_alb_load_balancer_bandwidth_package_attachment" "full" {
  load_balancer_id     = "alb-mock0002"
  bandwidth_package_id = "bwp-mock0002"

  timeouts {
    create = "20m"
    delete = "20m"
  }
}
