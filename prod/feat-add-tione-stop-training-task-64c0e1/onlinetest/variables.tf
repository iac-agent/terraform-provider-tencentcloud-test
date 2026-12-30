# Online test of the tencentcloud_tione_stop_training_task action
# (StopTrainingTask + DescribeTrainingTask async wait, TI-ONE v20211111).
#
# Only credentials and the dependency resource id (training_task_id) are
# injected at execution time; every other variable carries a usable default
# so the module plans with no manual input. No parameter value or secret is
# committed to this repository.

variable "region" {
  description = "Tencent Cloud region where the TI-ONE training task lives, e.g. `ap-guangzhou`."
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

# ---------------------------------------------------------------------------
# Dependency resource id (page 「01 执行前置」, injected as __dep__<key>).
# Empty => the test self-creates a minimal pay-as-you-go training task below;
# filled => the existing training task id is used and nothing is created for
# it. NOTE: the test STOPS the provided task (a real, one-way cloud effect),
# so only point it at a task whose stop is acceptable.
# ---------------------------------------------------------------------------

variable "training_task_id" {
  description = "ID of the TI-ONE training task to stop (e.g. `train-23091792777383936`). Leave empty to let the test self-create a minimal pay-as-you-go training task (destroyed at the end of the run); when filled, the test stops that existing task and leaves it STOPPED."
  type        = string
  default     = ""
}

variable "ti_project_id" {
  description = "TI workspace ID of the training task. Empty means the default workspace; a non-default workspace must fill its workspace ID."
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# Business parameters of the self-created training task (usable defaults).
# Only used when training_task_id is empty.
# ---------------------------------------------------------------------------

variable "task_name" {
  description = "Name of the self-created training task. Unique per task: letters/digits/underscore/hyphen, <=60 chars, must start with a letter or digit."
  type        = string
  default     = "ai-online-64c0e1"
}

variable "charge_type" {
  description = "Billing mode of the self-created training task. `POSTPAID_BY_HOUR` (pay-as-you-go) is the cheapest legal value for an online test."
  type        = string
  default     = "POSTPAID_BY_HOUR"
}

variable "instance_type" {
  description = "Cheapest documented postpaid compute specification for the WORKER role: `TI.S.LARGE.POST` (4C8G)."
  type        = string
  default     = "TI.S.LARGE.POST"
}

variable "start_cmd" {
  description = "Minimal long-running startup command of the self-created training task: keeps the task in RUNNING long enough for StopTrainingTask to take effect."
  type        = string
  default     = "sleep 600"
}

variable "invoke_timeout" {
  description = "Upper bound of the action's asynchronous stop wait (timeouts.invoke), e.g. `15m` (matches the provider default)."
  type        = string
  default     = "15m"
}

variable "create_timeout" {
  description = "Upper bound of the self-created training task creation wait (timeouts.create), e.g. `30m`."
  type        = string
  default     = "30m"
}
