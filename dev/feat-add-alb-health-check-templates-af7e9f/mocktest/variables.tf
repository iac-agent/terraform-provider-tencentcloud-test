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

variable "filter_template_name" {
  description = "Template name used by the HealthCheckTemplateName filter."
  type        = string
  default     = "tf-mock-hct-one"
}

variable "template_ids" {
  description = "Health check template ids used by the HealthCheckTemplateIds query."
  type        = list(string)
  default     = ["hct-mock0001", "hct-mock0002"]
}
