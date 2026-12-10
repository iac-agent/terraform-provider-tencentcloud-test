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

variable "health_check_protocol_filter" {
  description = "Value of the HealthCheckProtocol filter used by the protocol-filtered query: HTTP / HTTPS / TCP / GRPC / GRPCS. A protocol name is a fixed domain constant, so no template has to exist for the filter itself; the assertions require every returned template to carry this protocol."
  type        = string

  validation {
    condition     = contains(["HTTP", "HTTPS", "TCP", "GRPC", "GRPCS"], var.health_check_protocol_filter)
    error_message = "health_check_protocol_filter must be one of HTTP, HTTPS, TCP, GRPC, GRPCS."
  }
}
