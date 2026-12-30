# Online test of the tencentcloud_tione_start_training_task action (tione
# v20211111, StartTrainingTask + DescribeTrainingTask poll).
#
# Only the credentials and the training task id dependency are injected at
# execution time (dependencyFields.training_task_id -> TF_VAR_training_task_id
# from the "01 执行前置" panel). Every other variable carries a usable default,
# so the module plans with no manual input. No parameter value or secret is
# committed to this repository.

variable "region" {
  description = "Tencent Cloud region hosting the TI-ONE training task, e.g. ap-guangzhou."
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
# Dependency resource id (page 「01 执行前置」, injected as __dep__training_task_id
# -> TF_VAR_training_task_id).
#
# tencentcloud_tione_start_training_task is a one-time action: it only starts
# an EXISTING training task (StartTrainingTask), it never creates one. So the
# training task id is a hard dependency: the empty default is rejected by the
# precondition in main.tf and a missing dependency fails fast at plan time
# (before any cloud API call).
# ---------------------------------------------------------------------------

variable "training_task_id" {
  description = "ID of the existing TI-ONE training task to start (e.g. train-23091792777383936). Must be a STOPPED task that is safe to start; the test starts it and leaves it running."
  type        = string
  default     = ""
}

variable "ti_project_id" {
  description = "TI workspace ID of the training task. Empty means the default workspace; a task living in a non-default workspace needs its workspace ID here."
  type        = string
  default     = ""
}

variable "invoke_timeout" {
  description = "Upper bound of the asynchronous StartTrainingTask wait (the action's timeouts.invoke). 30m tolerates image pulling / scheduling on a cold node."
  type        = string
  default     = "30m"
}
