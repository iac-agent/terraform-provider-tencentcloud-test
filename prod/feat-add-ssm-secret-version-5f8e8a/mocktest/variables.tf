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

variable "secret_name" {
  description = "Secret name used by the ssm secret version mock tests."
  type        = string
  default     = "tf-test-secret"
}

variable "version_id" {
  description = "Version id used by the ssm secret version mock tests."
  type        = string
  default     = "v-mock-001"
}

variable "version_stage" {
  description = "Version stage used by the ssm secret version mock tests."
  type        = string
  default     = "Stage_Current"
}
