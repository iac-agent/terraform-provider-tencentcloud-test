variable "region" {
  description = "Tencent Cloud region hosting the TI-ONE training task, e.g. `ap-guangzhou`."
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

variable "task_name" {
  description = "Training task name. Unique per run: letters/digits/underscore/hyphen, <=60 chars, must start with a letter or digit."
  type        = string
  default     = "ai-online-3A2FWH"
}

variable "charge_type" {
  description = "Billing mode of the training task. `POSTPAID_BY_HOUR` (pay-as-you-go) is the cheapest legal value for an online test."
  type        = string
  default     = "POSTPAID_BY_HOUR"
}

variable "instance_type" {
  description = "Cheapest documented postpaid compute specification for the WORKER role: `TI.S.LARGE.POST` (4C8G)."
  type        = string
  default     = "TI.S.LARGE.POST"
}

variable "start_cmd" {
  description = "Minimal legal startup command of the training task; a no-op echo keeps the container cost at the minimum."
  type        = string
  default     = "echo agentflow-online-done"
}
