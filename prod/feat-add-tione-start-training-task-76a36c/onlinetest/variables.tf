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

# Dependency resource id: the training task this test starts / stops. It is
# injected as TF_VAR_training_task_id from the "01 执行前置" panel
# (dependencyFields.training_task_id); the empty default is rejected by the
# precondition in main.tf so a missing dependency fails fast at plan time.
variable "training_task_id" {
  description = "ID of the existing TI-ONE training task to start / stop (dependency resource, e.g. `train-xxxxxxxx`). Use a STOPPED pay-as-you-go task; the test leaves it STOPPED."
  type        = string
  default     = ""
}

variable "ti_project_id" {
  description = "TI workspace ID of the training task. Empty means the default workspace; a non-default workspace must fill its workspace ID."
  type        = string
  default     = ""
}

variable "desired_status_start" {
  description = "Desired status driving StartTrainingTask on create (OneOf RUNNING / STOPPED)."
  type        = string
  default     = "RUNNING"
}

variable "desired_status_stop" {
  description = "Desired status driving StopTrainingTask on update (in-place, status is not ForceNew)."
  type        = string
  default     = "STOPPED"
}

variable "create_timeout" {
  description = "Upper bound of the asynchronous start / stop wait. 30m matches the provider default and tolerates image pulling on a cold node."
  type        = string
  default     = "30m"
}
