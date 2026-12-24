variable "region" {
  description = "Tencent Cloud region of the dependency load balancer / listener (ALB v20251030 must be available there). Defaults to ap-guangzhou; change it only together with the dependency ids."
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
  description = "ID of an existing new-generation ALB instance (format alb-xxxxxxxx) owned by the execution credentials. The test forwarding rule is created on the listener of this instance. This provider build manages the rule only, so the instance cannot be self-created by the test."
  type        = string
  default     = ""
}

variable "listener_id" {
  description = "ID of an existing L7 listener (format lst-xxxxxxxx) on the dependency load balancer. The test forwarding rule is created under this listener; it must belong to load_balancer_id. This provider build manages the rule only, so the listener cannot be self-created by the test."
  type        = string
  default     = ""
}

# --- business parameters (generated test values; not user input) ---

variable "priority" {
  description = "Priority of the forwarding rule (1~10000, unique among the rules of the same listener). Defaults to 9999 to lower the chance of collision with existing rules; the update run changes it to 9998 to exercise the in-place ModifyRulesAttributes path."
  type        = number
  default     = 9999
}

variable "rule_name" {
  description = "Name of the forwarding rule. Defaults to the generated unique test value ai-online-c52eaf; the update run renames it to ai-online-c52eaf-renamed."
  type        = string
  default     = "ai-online-c52eaf"
}

variable "rule_path" {
  description = "Path match value of the only condition (length 1~128). Defaults to /api; the update run changes it to /renamed to exercise the in-place ModifyRulesAttributes path."
  type        = string
  default     = "/api"
}
