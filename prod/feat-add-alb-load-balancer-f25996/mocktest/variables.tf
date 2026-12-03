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

variable "internet_lb_name" {
  description = "Name of the Internet load balancer, changed by the update run."
  type        = string
  default     = "tf-mock-alb-internet"
}

variable "internet_address_type" {
  description = "Address type of the Internet load balancer, changed by the update run."
  type        = string
  default     = "Internet"
}

variable "internet_security_group_ids" {
  description = "Security groups bound to the Internet load balancer, changed by the update run."
  type        = set(string)
  default     = ["sg-mock0001"]
}
