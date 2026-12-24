variable "region" {
  description = "Tencent Cloud region for the ALB health check template (e.g. ap-guangzhou)."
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

# ==============================================================================
# Business parameters of tencentcloud_alb_health_check_template.
# The health check template is a standalone ALB resource: it references no
# other resource id, so every value below is an auto-generated test default
# (no user input channel exists; values are never left empty).
# ==============================================================================

variable "health_check_template_name" {
  description = "Name of the created health check template (1-255 chars; letters, digits, Chinese, dot, underscore, dash)."
  type        = string
  default     = "ai-online-dcfjgw-hct"
}

variable "health_check_template_name_updated" {
  description = "New template name used by the update run block to exercise ModifyHealthCheckTemplate in place."
  type        = string
  default     = "ai-online-dcfjgw-hct-u"
}

variable "health_check_protocol" {
  description = "Health check protocol. Valid values: HTTP, HTTPS, TCP, GRPC, GRPCS."
  type        = string
  default     = "HTTP"
}

variable "health_check_port" {
  description = "Backend server port the health check accesses. Value range: 0-65535 (0 means the backend server port)."
  type        = number
  default     = 8080
}

variable "health_check_interval" {
  description = "Health check interval in seconds. Value range: 2-300."
  type        = number
  default     = 10
}

variable "health_check_interval_updated" {
  description = "New health check interval (seconds, 2-300) used by the update run block."
  type        = number
  default     = 30
}

variable "health_check_timeout" {
  description = "Health check response timeout in seconds. Value range: 2-60."
  type        = number
  default     = 5
}

variable "health_check_healthy_threshold" {
  description = "Consecutive successes needed to mark a backend healthy. Value range: 2-10."
  type        = number
  default     = 3
}

variable "health_check_unhealthy_threshold" {
  description = "Consecutive failures needed to mark a backend unhealthy. Value range: 2-10."
  type        = number
  default     = 3
}

variable "health_check_method" {
  description = "Health check method. Valid values: GET, HEAD (effective for HTTP/HTTPS protocols)."
  type        = string
  default     = "GET"
}

variable "health_check_path" {
  description = "Forwarding rule path of the health check (1-80 chars, must start with /)."
  type        = string
  default     = "/healthz"
}

variable "health_check_host" {
  description = "Health check domain name (1-255 chars, lowercase letters, digits, dashes and dots; effective for HTTP/HTTPS/GRPC/GRPCS protocols)."
  type        = string
  default     = "example.com"
}

variable "health_check_http_version" {
  description = "Health check HTTP protocol version. Valid values: HTTP1.1, HTTP1.0."
  type        = string
  default     = "HTTP1.1"
}

variable "health_check_codes" {
  description = "Health check status codes. For HTTP/HTTPS: http_1xx-http_5xx; for GRPC/GRPCS: numeric values or ranges such as \"20\", \"0-99\"."
  type        = set(string)
  default     = ["http_1xx", "http_2xx"]
}

variable "tags" {
  description = "Tags attached to the created health check template (create-only; changing them replaces the resource)."
  type = set(object({
    tag_key   = string
    tag_value = string
  }))
  default = [
    {
      tag_key   = "created-by"
      tag_value = "agentflow"
    },
  ]
}
