variable "region" {
  description = "Tencent Cloud region of the ALB health check template."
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
  description = "Name prefix of the new health check template (1-251 characters; the literal suffix -tfagentflow is appended in main.tf). The second run block overrides it to exercise the in-place update path."
  type        = string
  default     = "tf-agentflow-hct"
}

variable "health_check_protocol" {
  description = "Health check protocol: HTTP / HTTPS / TCP / GRPC / GRPCS."
  type        = string
  default     = "HTTP"
}

variable "health_check_port" {
  description = "Port used by the health check to reach the backend server, 0-65535 (0 means the backend server port)."
  type        = number
  default     = 8080
}

variable "health_check_interval" {
  description = "Health check interval in seconds, 2-300. The second run block overrides it to exercise the in-place update path."
  type        = number
  default     = 10
}

variable "health_check_timeout" {
  description = "Health check response timeout in seconds, 2-60 (must be shorter than health_check_interval)."
  type        = number
  default     = 5
}

variable "health_check_healthy_threshold" {
  description = "Consecutive successful checks before the backend turns healthy, 2-10."
  type        = number
  default     = 3
}

variable "health_check_unhealthy_threshold" {
  description = "Consecutive failed checks before the backend turns unhealthy, 2-10."
  type        = number
  default     = 3
}

variable "health_check_codes" {
  description = "Health check status codes. For HTTP/HTTPS: http_1xx / http_2xx / http_3xx / http_4xx / http_5xx; for GRPC/GRPCS: numbers or ranges inside 0-99."
  type        = set(string)
  default     = ["http_2xx"]
}

variable "health_check_host" {
  description = "Health check domain name (1-255 lowercase letters, digits, '-' and '.'). Only effective for HTTP/HTTPS/GRPC/GRPCS."
  type        = string
  default     = "tf-agentflow.example.com"
}

variable "health_check_path" {
  description = "Health check forwarding path, 1-80 characters, must start with '/' (e.g. /healthz). Only effective for HTTP/HTTPS/GRPC/GRPCS."
  type        = string
  default     = "/healthz"
}

variable "health_check_method" {
  description = "Health check request method for HTTP/HTTPS: GET or HEAD."
  type        = string
  default     = "GET"
}

variable "health_check_http_version" {
  description = "Health check HTTP protocol version for HTTP/HTTPS: HTTP1.1 or HTTP1.0."
  type        = string
  default     = "HTTP1.1"
}

variable "tag_key" {
  description = "Key of the single tag attached to the template (tags changes force a replacement, so they are only set on create)."
  type        = string
  default     = "createdBy"
}

variable "tag_value" {
  description = "Value of the single tag attached to the template."
  type        = string
  default     = "tf-agentflow"
}
