variable "region" {
  description = "Tencent Cloud region of the dependency load balancer and target group (ALB v20251030 must be available there). Defaults to ap-guangzhou; change it only together with the dependency ids."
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

# --- dependency ids (filled in the "01 执行前置" form, injected as TF_VAR_*) ---

variable "load_balancer_id" {
  description = "ID of an existing new-generation ALB instance (format alb-xxxxxxxx) owned by the execution credentials. The test listeners are created on it. Must live in the same VPC as target_group_id. The provider build of this task manages only listeners, so this id cannot be self-created by the test."
  type        = string
  default     = ""
}

variable "target_group_id" {
  description = "ID of an existing ALB target group (format lbtg-xxxxxxxx) used as the default forwarding target of both test listeners. Must belong to the same VPC as the load balancer. The provider build of this task manages only listeners, so this id cannot be self-created by the test."
  type        = string
  default     = ""
}

# --- business parameters (generated test values; not user input) ---

variable "listener_port" {
  description = "Front-end port of the minimal listener (1~65535). Defaults to 18080; must not be occupied by another listener on the dependency load balancer."
  type        = number
  default     = 18080
}

variable "listener_port_full" {
  description = "Front-end port of the full-featured listener (1~65535). Defaults to 18081; must not be occupied by another listener on the dependency load balancer."
  type        = number
  default     = 18081
}

variable "listener_name" {
  description = "Name of the minimal listener. Defaults to the generated unique test value ai-online-0a6637."
  type        = string
  default     = "ai-online-0a6637"
}

variable "listener_name_full" {
  description = "Name of the full-featured listener. Defaults to the generated unique test value ai-online-0a6637-full; the update run renames it to ai-online-0a6637-full-renamed."
  type        = string
  default     = "ai-online-0a6637-full"
}

variable "request_timeout" {
  description = "Connection request timeout in seconds (1~600) of the full-featured listener. Defaults to 120; the update run changes it to 180 to exercise the in-place ModifyListenerAttributes path."
  type        = number
  default     = 120
}
