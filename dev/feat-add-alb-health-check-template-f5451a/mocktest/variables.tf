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

variable "health_check_template_name" {
  description = "Name of the fully configured health check template."
  type        = string
  default     = "tf-mock-hct-full"
}

variable "health_check_protocol" {
  description = "Health check protocol of the fully configured template."
  type        = string
  default     = "HTTP"
}

variable "health_check_port" {
  description = "Health check port of the fully configured template."
  type        = number
  default     = 80
}

variable "health_check_codes" {
  description = "Health check status codes of the fully configured template."
  type        = list(string)
  default     = ["http_2xx"]
}

variable "health_check_interval" {
  description = "Health check interval (seconds) of the fully configured template."
  type        = number
  default     = 5
}

variable "health_check_timeout" {
  description = "Health check timeout (seconds) of the fully configured template."
  type        = number
  default     = 2
}

variable "health_check_healthy_threshold" {
  description = "Healthy threshold of the fully configured template."
  type        = number
  default     = 3
}

variable "health_check_unhealthy_threshold" {
  description = "Unhealthy threshold of the fully configured template."
  type        = number
  default     = 3
}

variable "health_check_host" {
  description = "Health check host of the fully configured template."
  type        = string
  default     = "mock.example.com"
}

variable "tag_key" {
  description = "Tag key of the first tag of the fully configured template."
  type        = string
  default     = "env"
}

variable "tag_value" {
  description = "Tag value of the first tag of the fully configured template."
  type        = string
  default     = "mock"
}

variable "tcp_template_name" {
  description = "Name of the TCP health check template."
  type        = string
  default     = "tf-mock-hct-tcp"
}
