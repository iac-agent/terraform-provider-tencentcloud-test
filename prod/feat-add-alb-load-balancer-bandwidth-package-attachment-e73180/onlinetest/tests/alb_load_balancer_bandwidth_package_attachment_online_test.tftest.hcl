# Online tests for tencentcloud_alb_load_balancer_bandwidth_package_attachment
# (alb v20251030). No override_resource / mock here: every assert checks what
# the real cloud returned.
#
# Prerequisites (filled in the 执行前置 step, injected as TF_VAR_*):
#   - load_balancer_id: an existing Internet-facing ALB instance (alb-xxxxxxxx)
#     whose zone EIPs are pay-by-traffic so it can join a shared bandwidth
#     package;
#   - bandwidth_package_id: an existing shared bandwidth package
#     (bwp-xxxxxxxx) in the same region.
#
# `terraform test` destroys the attachment at the end of the run
# (DisassociateBandwidthPackageFromLoadBalancer + DescribeAsyncJobs polling);
# the pre-existing ALB instance and shared bandwidth package are left untouched.

run "apply_attach_bandwidth_package" {
  command = apply

  # --- identity: composite id <load_balancer_id>#<bandwidth_package_id> ---
  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id != ""
    error_message = "id should be the non-empty composite attachment id returned after binding"
  }

  assert {
    condition     = can(regex("^alb-[0-9A-Za-z]{8}#bwp-[0-9A-Za-z]+$", tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id))
    error_message = "id should be formatted as <load_balancer_id>#<bandwidth_package_id>, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id == "${var.load_balancer_id}#${var.bandwidth_package_id}"
    error_message = "id should equal ${var.load_balancer_id}#${var.bandwidth_package_id}, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id}"
  }

  # --- the two Required identifiers read back unchanged (Create only succeeds
  # after DescribeLoadBalancerDetail reports the binding in the parent load
  # balancer billing config) ---
  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id == var.load_balancer_id
    error_message = "load_balancer_id should read back as ${var.load_balancer_id}, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id == var.bandwidth_package_id
    error_message = "bandwidth_package_id should read back as ${var.bandwidth_package_id}, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id}"
  }

  # --- Optional timeouts block accepted by the schema ---
  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.timeouts.create == var.timeouts_create && tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.timeouts.delete == var.timeouts_delete
    error_message = "timeouts (create/delete) should be accepted and planned as ${var.timeouts_create}/${var.timeouts_delete}, got: ${jsonencode(tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.timeouts)}"
  }
}

# Re-planning the very same configuration refreshes the state through Read
# (DescribeLoadBalancerDetail): if the binding is gone on the cloud side the
# provider drops the resource from state and the plan wants to recreate it, so
# the composite id would become unknown and the assertions below fail.
run "plan_no_drift_after_apply" {
  command = plan

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id == "${var.load_balancer_id}#${var.bandwidth_package_id}"
    error_message = "re-plan must keep the existing attachment id ${var.load_balancer_id}#${var.bandwidth_package_id} (binding still present on the cloud), got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id == var.load_balancer_id
    error_message = "after refresh load_balancer_id should stay ${var.load_balancer_id}, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id == var.bandwidth_package_id
    error_message = "after refresh bandwidth_package_id should stay ${var.bandwidth_package_id}, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id}"
  }
}

# The only Optional mutable block is timeouts: changing it must be applied in
# place (Update), never replace the binding. load_balancer_id /
# bandwidth_package_id are RequiresReplace and stay untouched.
run "apply_update_timeouts" {
  command = apply

  variables {
    timeouts_create = "20m"
    timeouts_delete = "20m"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id == "${var.load_balancer_id}#${var.bandwidth_package_id}"
    error_message = "a timeouts change must not replace the attachment, id should stay ${var.load_balancer_id}#${var.bandwidth_package_id}, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.timeouts.create == "20m" && tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.timeouts.delete == "20m"
    error_message = "timeouts should read back as 20m/20m after the in-place update, got: ${jsonencode(tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.timeouts)}"
  }

  assert {
    condition     = tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id == var.load_balancer_id && tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id == var.bandwidth_package_id
    error_message = "the bound identifiers must stay unchanged by the timeouts update, got: ${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.load_balancer_id}#${tencentcloud_alb_load_balancer_bandwidth_package_attachment.example.bandwidth_package_id}"
  }
}
