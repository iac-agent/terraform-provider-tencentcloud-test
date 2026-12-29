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

variable "name" {
  description = "Name of the 'full' organization policy."
  type        = string
  default     = "tf-mock-policy-full"
}

variable "content" {
  description = "Policy content (CAM policy syntax) of the 'full' organization policy."
  type        = string
  default     = "{\"version\":\"2.0\",\"statement\":[]}"
}

variable "policy_type" {
  description = "Policy type of the 'full' organization policy."
  type        = string
  default     = "SERVICE_CONTROL_POLICY"
}

variable "description" {
  description = "Description of the 'full' organization policy."
  type        = string
  default     = "created by tf mock test"
}
