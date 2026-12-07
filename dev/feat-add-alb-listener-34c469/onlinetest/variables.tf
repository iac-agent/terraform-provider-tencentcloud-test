variable "region" {
  description = "Tencent Cloud region where the ALB instance lives."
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
  description = "ID of an existing application load balancer (alb-xxxxxxxx) the new listener is attached to. Only the listener is created/updated/destroyed by this test; the load balancer itself is never modified. Must be owned by the execution credentials."
  type        = string
}

variable "target_group_id" {
  description = "Existing target group ID (lbtg-xxxxxxxx) the listener default action forwards traffic to. The target group itself is not created or modified by this test. Must be owned by the execution credentials."
  type        = string
}

variable "listener_name" {
  description = "Name of the new listener (1-255 characters). The second run block overrides it to exercise the in-place update path, so pick a name that is not used by any other listener you care about."
  type        = string
  default     = "tf-agentflow-listener"
}

variable "listener_port" {
  description = "Frontend port of the new listener, 1-65535. Must be a free port on the load balancer (e.g. 8080)."
  type        = number
  default     = 8080
}

variable "idle_timeout" {
  description = "Connection idle timeout in seconds, 1-600. The second run block overrides it to exercise the in-place update path."
  type        = number
  default     = 30
}
