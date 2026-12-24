# Execution-time inputs:
#   - secret_id / secret_key: injected credentials.
#   - load_balancer_id / listener_id / certificate_id: dependency resource ids
#     filled in the "01 执行前置" step (injected as TF_VAR_load_balancer_id /
#     TF_VAR_listener_id / TF_VAR_certificate_id). The attachment binds an
#     additional (non-default) server certificate to an HTTPS listener of an
#     existing new-generation ALB instance, and this provider build manages
#     neither the ALB listener nor the SSL certificate, so all three ends must
#     exist beforehand.
# Everything else carries a usable default so the module plans without any
# manual input.

variable "region" {
  description = "Tencent Cloud region where the ALB instance / HTTPS listener live (ALB v20251030 must be available in this region, e.g. ap-guangzhou)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

# --- dependency resource ids (user fills these in the 执行前置 step) ---

variable "load_balancer_id" {
  description = "Existing new-generation ALB instance id (format alb- followed by 8 alphanumeric chars, e.g. alb-f8q2xk9m) that owns the HTTPS listener. Must be in var.region and owned by the execution credentials. Leave empty only when it is filled through the 执行前置 dependency form."
  type        = string
  default     = ""

  validation {
    condition     = var.load_balancer_id == "" || can(regex("^alb-[0-9A-Za-z]{8}$", var.load_balancer_id))
    error_message = "load_balancer_id must look like alb-xxxxxxxx when provided, or be left empty to fill it in the dependency form."
  }
}

variable "listener_id" {
  description = "Existing HTTPS (or QUIC) listener id (format lst- followed by 8 alphanumeric chars, e.g. lst-a1b2c3d4) on var.load_balancer_id. Additional certificates can only be attached to a listener that already has a default server certificate. Leave empty only when it is filled through the 执行前置 dependency form."
  type        = string
  default     = ""

  validation {
    condition     = var.listener_id == "" || can(regex("^lst-[0-9A-Za-z]{8}$", var.listener_id))
    error_message = "listener_id must look like lst-xxxxxxxx when provided, or be left empty to fill it in the dependency form."
  }
}

variable "certificate_id" {
  description = "Existing server (SVR) SSL certificate id owned by the execution credentials, used as the additional certificate bound to the listener. It must be a valid server certificate that is NOT already bound to var.listener_id (neither as the default certificate nor as an additional certificate). Leave empty only when it is filled through the 执行前置 dependency form."
  type        = string
  default     = ""
}

# --- business parameters (usable defaults, no manual input needed) ---

variable "timeouts_create" {
  description = "Value of the Optional timeouts.create attribute of the attachment (Go duration string). Starts at 15m; the update run block sets it to 20m together with timeouts_delete to exercise the in-place timeouts update path."
  type        = string
  default     = "15m"
}

variable "timeouts_delete" {
  description = "Value of the Optional timeouts.delete attribute of the attachment (Go duration string). Starts at 15m; the update run block sets it to 20m."
  type        = string
  default     = "15m"
}
