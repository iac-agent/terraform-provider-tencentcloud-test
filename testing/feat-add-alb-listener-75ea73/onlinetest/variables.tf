variable "region" {
  description = "Tencent Cloud region of the new-generation ALB instance (the ALB 2025-10-30 API must be available in this region)."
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

variable "load_balancer_id" {
  description = "ID of the existing new-generation ALB instance (format `alb-xxxxxxxx`) the test listener is created on. It must belong to the executing account and live in var.region. The provider does not manage ALB instances yet, so the parent has to be supplied; only the listener itself is created and destroyed by this test."
  type        = string
}

variable "target_group_id" {
  description = "ID of an ALB target group (format `lbtg-xxxxxxxx`) used as the default forwarding target of the listener. It must belong to the same ALB/VPC and its backend protocol must match the listener protocol (`HTTP`), otherwise CreateListener fails with UnsupportedOperation.TargetGroupProtocolMismatch."
  type        = string
}

variable "listener_port" {
  description = "Front-end port of the test listener, 1~65535. Must not be used by another listener of the same ALB instance, e.g. `18080`."
  type        = number
}

variable "listener_name" {
  description = "Custom name of the test listener, 1~255 characters (Chinese, letters, digits, `-`, `/`, `.`, `_`). Leave empty to use the generated default name `alb-listener-tfagentflow`."
  type        = string
  default     = null
}

variable "idle_timeout" {
  description = "Connection idle timeout of the listener in seconds, 1~600. Defaults to 60 (away from the API default 15 so the read-back assertion is meaningful)."
  type        = number
  default     = 60
}

variable "request_timeout" {
  description = "Connection request timeout of the listener in seconds, 1~600. Defaults to 120 (away from the API default 60)."
  type        = number
  default     = 120
}
