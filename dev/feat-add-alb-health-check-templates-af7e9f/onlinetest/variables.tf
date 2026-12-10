variable "region" {
  description = "Tencent Cloud region queried by tencentcloud_alb_health_check_templates (DescribeHealthCheckTemplates, ALB v2025-10-30)."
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

variable "health_check_template_name" {
  description = "Existing health check template name used to build the HealthCheckTemplateName filter, e.g. a template already present in the target account/region. Never hard-coded in the repo."
  type        = string
}

variable "health_check_template_id" {
  description = "Existing health check template id (format hct-xxxxxxxx) used for the HealthCheckTemplateIds exact-lookup case."
  type        = string
}
