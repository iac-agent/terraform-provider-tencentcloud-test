provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for tencentcloud_alb_load_balancer_bandwidth_package_attachment
# (alb v20251030):
#   Create -> AssociateBandwidthPackageWithLoadBalancer (+ DescribeAsyncJobs
#             polling, then DescribeLoadBalancerDetail read-back)
#   Read   -> DescribeLoadBalancerDetail (binding read from the parent load
#             balancer billing config)
#   Delete -> DisassociateBandwidthPackageFromLoadBalancer (+ DescribeAsyncJobs
#             polling)
#
# The attachment binds an existing shared bandwidth package to an existing ALB
# instance. Both ends are dependency resources supplied by the user in the
# "01 执行前置" step: this test never creates a public-facing ALB/EIP nor a
# region-wide shared bandwidth package (which would change the network billing
# mode of the whole region), and it never touches any other resource. The only
# managed object created here is the attachment itself; `terraform test`
# destroys it at the end of the run (Disassociate...), leaving the ALB instance
# and the bandwidth package exactly as they were.
#
# Every configurable attribute of the attachment (load_balancer_id,
# bandwidth_package_id) is RequiresReplace, so the only Optional block that can
# be changed in place is `timeouts`; the update run block exercises that path.
resource "tencentcloud_alb_load_balancer_bandwidth_package_attachment" "example" {
  load_balancer_id     = var.load_balancer_id
  bandwidth_package_id = var.bandwidth_package_id

  timeouts {
    create = var.timeouts_create
    delete = var.timeouts_delete
  }

  lifecycle {
    precondition {
      condition     = var.load_balancer_id != ""
      error_message = "load_balancer_id must be provided: an existing Internet-facing ALB instance id (alb-xxxxxxxx, with pay-by-traffic EIPs) in var.region that can join a shared bandwidth package."
    }

    precondition {
      condition     = var.bandwidth_package_id != ""
      error_message = "bandwidth_package_id must be provided: an existing shared bandwidth package id (bwp-xxxxxxxx) in the same region as load_balancer_id."
    }
  }
}

output "attachment_id" {
  description = "Composite id of the attachment: <load_balancer_id>#<bandwidth_package_id>."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id
}

output "attachment_load_balancer_id" {
  description = "Load balancer id configured on the attachment."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id
}

output "attachment_bandwidth_package_id" {
  description = "Bandwidth package id configured on the attachment."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id
}
