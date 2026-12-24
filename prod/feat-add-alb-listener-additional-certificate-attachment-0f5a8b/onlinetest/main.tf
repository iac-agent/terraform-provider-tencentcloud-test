provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for tencentcloud_alb_listener_additional_certificate_attachment
# (alb v20251030):
#   Create -> AssociateListenerAdditionalCertificates (+ DescribeAsyncJobs
#             polling, then DescribeListenerCertificates read-back)
#   Read   -> DescribeListenerCertificates (the binding is looked up among the
#             listener certificates with IsDefault = false and dropped from
#             state if it is gone)
#   Delete -> DisassociateListenerAdditionalCertificates (+ DescribeAsyncJobs
#             polling)
#
# Every configurable attribute (load_balancer_id / listener_id /
# certificate_id) is RequiresReplace; the only Optional mutable block is
# `timeouts`, which the update run block changes in place.
#
# All three ends of the binding are dependency resources filled in the
# "01 执行前置" step (this provider build manages neither an ALB listener nor
# an SSL certificate, and the listener must belong to the given load balancer).
# The only managed object created here is the attachment itself; `terraform
# test` unbinds it at the end of the run (Disassociate...), leaving the ALB
# instance, the listener and the certificate exactly as they were.
resource "tencentcloud_alb_listener_additional_certificate_attachment" "example" {
  load_balancer_id = var.load_balancer_id
  listener_id      = var.listener_id
  certificate_id   = var.certificate_id

  timeouts {
    create = var.timeouts_create
    delete = var.timeouts_delete
  }

  lifecycle {
    precondition {
      condition     = var.load_balancer_id != ""
      error_message = "load_balancer_id must be provided: an existing new-generation ALB instance id (alb-xxxxxxxx) in var.region that owns listener_id."
    }

    precondition {
      condition     = var.listener_id != ""
      error_message = "listener_id must be provided: an existing HTTPS listener id (lst-xxxxxxxx) of load_balancer_id that already has a default server certificate."
    }

    precondition {
      condition     = var.certificate_id != ""
      error_message = "certificate_id must be provided: an existing server (SVR) SSL certificate id owned by the execution credentials and not yet bound to listener_id."
    }
  }
}

output "attachment_id" {
  description = "Composite id of the attachment: <load_balancer_id>#<listener_id>#<certificate_id>."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.example.id
}

output "attachment_load_balancer_id" {
  description = "Load balancer id configured on the attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.example.load_balancer_id
}

output "attachment_listener_id" {
  description = "Listener id configured on the attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.example.listener_id
}

output "attachment_certificate_id" {
  description = "Certificate id configured on the attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.example.certificate_id
}
