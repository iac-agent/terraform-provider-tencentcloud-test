# Execution-time inputs:
#   - secret_id / secret_key: injected credentials.
#   - target_group_id / eni_id: dependency resource ids filled in the
#     "01 执行前置" step (injected as TF_VAR_target_group_id / TF_VAR_eni_id).
# Everything else carries a usable default so the module plans without any
# manual input.

variable "region" {
  description = "Tencent Cloud region. Must be the region the ALB target group (target_group_id) lives in."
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

variable "target_group_id" {
  description = "Existing ALB target group id (`lbtg-` followed by 8 alphanumeric chars). The provider has no resource to create an ALB (v20251030) target group, so it must be pre-created in the ALB console or via the CreateTargetGroup API."
  type        = string
  default    = ""
}

variable "eni_id" {
  description = "Existing ENI id (`eni-xxxxxxxx`) in the SAME VPC as target_group_id. Its primary intranet IPv4 is registered into the target group as the backend target (an ALB target group of the Instance type only accepts real ENI intranet IPs)."
  type        = string
  default    = ""
}

# --- business parameters (usable defaults, no manual input needed) ---

variable "port" {
  description = "Port used by the real server, 1-65535."
  type        = number
  default     = 8080
}

variable "weight" {
  description = "Weight of the backend service, 0-100. Changed by the update run block of the test to exercise ModifyTargetsInTargetGroup."
  type        = number
  default     = 25
}
