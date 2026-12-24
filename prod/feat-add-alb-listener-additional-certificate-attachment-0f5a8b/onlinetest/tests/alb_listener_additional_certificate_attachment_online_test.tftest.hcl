# Online tests for tencentcloud_alb_listener_additional_certificate_attachment
# (alb v20251030). No override_resource / mock here: every assert checks what
# the real cloud returned.
#
# Prerequisites (filled in the 执行前置 step, injected as TF_VAR_*):
#   - load_balancer_id: an existing new-generation ALB instance (alb-xxxxxxxx);
#   - listener_id: an existing HTTPS listener (lst-xxxxxxxx) of that instance
#     that already has a default server certificate;
#   - certificate_id: an existing server (SVR) SSL certificate id that is not
#     yet bound to listener_id.
#
# `terraform test` unbinds the additional certificate at the end of each run
# block (DisassociateListenerAdditionalCertificates + DescribeAsyncJobs
# polling); the pre-existing ALB instance, listener and certificate are left
# untouched.

run "apply_attach_additional_certificate" {
  command = apply

  # --- identity: composite id <load_balancer_id>#<listener_id>#<certificate_id> ---
  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.id != ""
    error_message = "id should be the non-empty composite attachment id returned after binding"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.id == "${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}"
    error_message = "id should equal ${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.id}"
  }

  assert {
    condition     = can(regex("^alb-[0-9A-Za-z]{8}#lst-[0-9A-Za-z]{8}#[0-9A-Za-z_-]+$", tencentcloud_alb_listener_additional_certificate_attachment.example.id))
    error_message = "id should be formatted parent-first as <alb-xxxxxxxx>#<lst-xxxxxxxx>#<certificate_id>, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.id}"
  }

  # --- the three Required identifiers read back unchanged (Create only
  # succeeds after DescribeListenerCertificates reports the non-default
  # binding on the listener) ---
  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id == var.load_balancer_id
    error_message = "load_balancer_id should read back as ${var.load_balancer_id}, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id}"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id == var.listener_id
    error_message = "listener_id should read back as ${var.listener_id}, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id}"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id == var.certificate_id
    error_message = "certificate_id should read back as ${var.certificate_id}, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id}"
  }

  # --- Optional timeouts block accepted by the schema ---
  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.timeouts.create == var.timeouts_create && tencentcloud_alb_listener_additional_certificate_attachment.example.timeouts.delete == var.timeouts_delete
    error_message = "timeouts (create/delete) should be accepted and planned as ${var.timeouts_create}/${var.timeouts_delete}, got: ${jsonencode(tencentcloud_alb_listener_additional_certificate_attachment.example.timeouts)}"
  }

  assert {
    condition     = output.attachment_id == "${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}"
    error_message = "output attachment_id should resolve to the composite attachment id, got: ${output.attachment_id}"
  }
}

# Re-planning the very same configuration refreshes the state through Read
# (DescribeListenerCertificates): if the binding is gone on the cloud side the
# provider drops the resource from state and the plan wants to recreate it, so
# the composite id would become unknown and the assertions below fail.
run "plan_no_drift_after_apply" {
  command = plan

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.id == "${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}"
    error_message = "re-plan must keep the existing attachment id ${var.load_balancer_id}#${var.listener_id}#${var.certificate_id} (binding still present on the cloud), got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id == var.load_balancer_id && tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id == var.listener_id && tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id == var.certificate_id
    error_message = "after refresh the identifiers should stay ${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id}#${tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id}#${tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id}"
  }
}

# The only Optional mutable block is timeouts: changing it must be applied in
# place (Update), never replace the binding. load_balancer_id / listener_id /
# certificate_id are RequiresReplace and stay untouched.
run "apply_update_timeouts" {
  command = apply

  variables {
    timeouts_create = "20m"
    timeouts_delete = "20m"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.id == "${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}"
    error_message = "a timeouts change must not replace the attachment, id should stay ${var.load_balancer_id}#${var.listener_id}#${var.certificate_id}, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.timeouts.create == "20m" && tencentcloud_alb_listener_additional_certificate_attachment.example.timeouts.delete == "20m"
    error_message = "timeouts should read back as 20m/20m after the in-place update, got: ${jsonencode(tencentcloud_alb_listener_additional_certificate_attachment.example.timeouts)}"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id == var.load_balancer_id && tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id == var.listener_id && tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id == var.certificate_id
    error_message = "the bound identifiers must stay unchanged by the timeouts update, got: ${tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id}#${tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id}#${tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id}"
  }
}
