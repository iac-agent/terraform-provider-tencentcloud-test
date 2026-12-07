variable "region" {
  description = "Tencent Cloud region where the ALB health check template is created (the ALB 2025-10-30 API must be available in this region)."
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

variable "name_prefix" {
  description = "Prefix of the health check template name. The configuration always appends the fixed suffix `-tfagentflow`, so the final name is `<name_prefix>-tfagentflow` and can never collide with a template created outside this test, e.g. `alb-hct`."
  type        = string
}

variable "health_check_protocol" {
  description = "Health check protocol of the template: `HTTP`, `HTTPS`, `TCP`, `GRPC` or `GRPCS`. Defaults to HTTP so the path/host/method/http_version parameters take effect."
  type        = string
  default     = "HTTP"
}

variable "health_check_http_version" {
  description = "HTTP protocol version used by the health check: `HTTP1.1` (API default) or `HTTP1.0`. Defaults to HTTP1.0 (away from the API default) so the read-back assertion is meaningful. Only effective for HTTP/HTTPS."
  type        = string
  default     = "HTTP1.0"
}

variable "health_check_method" {
  description = "Health check method: `GET` or `HEAD` (API default). Defaults to GET (away from the API default). Only effective for HTTP/HTTPS."
  type        = string
  default     = "GET"
}

variable "health_check_path" {
  description = "Forwarding rule path of the health check, 1~80 characters and it must start with `/`, e.g. `/healthz`. Only effective for HTTP/HTTPS/GRPC/GRPCS."
  type        = string
  default     = "/healthz"
}

variable "health_check_host" {
  description = "Health check domain name, 1~255 characters built from lowercase letters, digits, `-` and `.`, e.g. `www.example.com`. Only effective for HTTP/HTTPS/GRPC/GRPCS."
  type        = string
  default     = "www.example.com"
}

variable "health_check_port" {
  description = "Port used by the health check to access the backend server, 0~65535; 0 (API default) means the port of the backend server. Defaults to 8080 (away from the API default)."
  type        = number
  default     = 8080
}

variable "health_check_codes" {
  description = "Health check status codes. For HTTP/HTTPS use values like `[\"http_2xx\"]` / `[\"http_2xx\", \"http_3xx\"]`; for GRPC/GRPCS use numeric values or ranges like `[\"12\"]` or `[\"0-99\"]`."
  type        = list(string)
  default     = ["http_2xx"]
}

variable "health_check_interval" {
  description = "Health check interval in seconds, 2~300; API default is 5. Defaults to 10 (away from the API default) so the read-back assertion is meaningful."
  type        = number
  default     = 10
}

variable "health_check_timeout" {
  description = "Health check response timeout in seconds, 2~60; API default is 2. Defaults to 5 (away from the API default)."
  type        = number
  default     = 5
}

variable "health_check_healthy_threshold" {
  description = "Number of consecutive successful health checks before the backend is marked healthy, 2~10; API default is 2. Defaults to 3 (away from the API default)."
  type        = number
  default     = 3
}

variable "health_check_unhealthy_threshold" {
  description = "Number of consecutive failed health checks before the backend is marked unhealthy, 2~10; API default is 2. Defaults to 4 (away from the API default)."
  type        = number
  default     = 4
}
