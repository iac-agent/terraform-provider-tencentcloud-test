# Execution-time inputs:
#   - secret_id / secret_key: injected credentials.
#   - vpc_id: dependency resource id filled in the "01 执行前置" step
#     (injected as TF_VAR_vpc_id); when empty the test self-creates a
#     dedicated VPC.
# Everything else carries a usable default so the module plans without any
# manual input.

variable "region" {
  description = "Tencent Cloud region where the ALB target group is created (ALB v20251030 must be available in this region)."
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

# --- dependency resource id (user may fill it in the 执行前置 step) ---

variable "vpc_id" {
  description = "Existing VPC id (`vpc-xxxxxxxx`) the target group is created in. Leave empty to let the test create a dedicated free VPC."
  type        = string
  default     = ""
}

# --- business parameters (usable defaults, no manual input needed) ---

variable "target_type" {
  description = "Target group type. Only `Instance` (Cvm/Eni backend type) is supported by the API."
  type        = string
  default     = "Instance"
}

variable "target_group_name" {
  description = "Target group name, 1-255 chars. Renamed by the update run block of the test to exercise ModifyTargetGroupAttributes."
  type        = string
  default     = "ai-online-p0y9tq-tg"
}

variable "scheduler_algorithm" {
  description = "Scheduling algorithm: `wrr` (cloud default, omitted at create to verify the computed default) or `wlc`. Set to `wlc` by the update run block."
  type        = string
  default     = null
}

variable "health_check_enabled" {
  description = "Whether to enable the health check. Starts `false`; the update run block flips it to `true` together with `health_check_protocol = \"TCP\"` (a TCP probe needs no health_check_host)."
  type        = bool
  default     = false
}

variable "health_check_protocol" {
  description = "Health check protocol: HTTP (default) / HTTPS / TCP / GRPC / GRPCS. Null at create (omitted); set to TCP by the update run block."
  type        = string
  default     = null
}

variable "sticky_session_enabled" {
  description = "Whether to enable session persistence. Kept `false` (the cheapest form; the cloud applies its documented defaults for the other leaves)."
  type        = bool
  default     = false
}
