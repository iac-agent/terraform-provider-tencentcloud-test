variable "region" {
  description = "Tencent Cloud region (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
}

variable "secret_key" {
  description = "Tencent Cloud secret key (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
  sensitive   = true
}

variable "task_name" {
  description = "Training task name."
  type        = string
  default     = "tf-mock-training-task"
}

variable "charge_type" {
  description = "Billing mode of the training task."
  type        = string
  default     = "POSTPAID_BY_HOUR"
}

variable "ti_project_id" {
  description = "TI-ONE workspace id."
  type        = string
  default     = "ti-project-mock0001"
}

variable "instance_type" {
  description = "Compute spec id used by the worker role."
  type        = string
  default     = "TI.S.MEDIUM.POST"
}

variable "tag_key" {
  description = "Tag key."
  type        = string
  default     = "env"
}

variable "tag_value" {
  description = "Tag value."
  type        = string
  default     = "mock"
}

variable "bucket" {
  description = "COS bucket used by code package / data / output paths."
  type        = string
  default     = "tf-mock-bucket-1250000000"
}

variable "code_path" {
  description = "Object path of the code package."
  type        = string
  default     = "/code/train/"
}

variable "output_path" {
  description = "Object path of the training output."
  type        = string
  default     = "/output/"
}

variable "start_cmd" {
  description = "Startup command of the task."
  type        = string
  default     = "python train.py"
}

variable "mapping_path" {
  description = "In-container mapping path of the data config."
  type        = string
  default     = "/data/training"
}

variable "env_name" {
  description = "Environment variable name."
  type        = string
  default     = "TF_ENV"
}

variable "env_value" {
  description = "Environment variable value."
  type        = string
  default     = "mock"
}

variable "queue_id" {
  description = "Queue id for scheduling."
  type        = string
  default     = "queue-mock0001"
}
