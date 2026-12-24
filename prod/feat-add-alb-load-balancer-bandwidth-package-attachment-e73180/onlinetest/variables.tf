# Execution-time inputs:
#   - secret_id / secret_key: injected credentials.
#   - load_balancer_id / bandwidth_package_id: dependency resource ids filled in
#     the "01 执行前置" step (injected as TF_VAR_load_balancer_id /
#     TF_VAR_bandwidth_package_id). The attachment binds an existing bandwidth
#     package to an existing ALB instance, so both ends must exist beforehand.
# Everything else carries a usable default so the module plans without any
# manual input.

variable "region" {
  description = "Tencent Cloud region where the ALB instance and the shared bandwidth package live (ALB v20251030 must be available in this region, e.g. ap-guangzhou)."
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
  description = "Existing ALB instance id (format alb- followed by 8 alphanumeric chars, e.g. alb-f8q2xk9m) that the bandwidth package is attached to. The instance must be in var.region, owned by the execution credentials, and be an Internet-facing (public) ALB using pay-by-traffic EIPs so that it can join a shared bandwidth package. Leave empty only when it is filled through the 执行前置 dependency form."
  type        = string
  default     = ""

  validation {
    condition     = var.load_balancer_id == "" || can(regex("^alb-[0-9A-Za-z]{8}$", var.load_balancer_id))
    error_message = "load_balancer_id must look like alb-xxxxxxxx when provided, or be left empty to fill it in the dependency form."
  }
}

variable "bandwidth_package_id" {
  description = "Existing shared bandwidth package id (format bwp-xxxxxxxx, e.g. bwp-q8m2x4pa) that is bound to var.load_balancer_id. Must be in the same region as the ALB instance and owned by the execution credentials. Leave empty only when it is filled through the 执行前置 dependency form."
  type        = string
  default     = ""

  validation {
    condition     = var.bandwidth_package_id == "" || can(regex("^bwp-[0-9A-Za-z]+$", var.bandwidth_package_id))
    error_message = "bandwidth_package_id must look like bwp-xxxxxxxx when provided, or be left empty to fill it in the dependency form."
  }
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
