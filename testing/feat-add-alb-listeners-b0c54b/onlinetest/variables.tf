variable "region" {
  description = "Tencent Cloud region of the ALB instance whose listeners are queried (the ALB 2025-10-30 API must be available in this region)."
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

variable "load_balancer_id" {
  description = "ID of an existing new-generation ALB instance (format `alb-xxxxxxxx`) owned by the executing account and living in var.region. It must already have at least one listener (format `lst-xxxxxxxx`), because the case asserts that DescribeListeners returns it. The data source under test is read-only: the ALB instance is only queried, never created, modified or deleted."
  type        = string
}

variable "listener_protocol" {
  description = "Listener protocol used by the `Protocol` filter of DescribeListeners: `HTTP` or `HTTPS`. It must match the protocol of the existing listeners of var.load_balancer_id, otherwise the filtered query returns an empty list."
  type        = string

  validation {
    condition     = contains(["HTTP", "HTTPS"], var.listener_protocol)
    error_message = "listener_protocol must be HTTP or HTTPS."
  }
}
