variable "region" {
  description = "Tencent Cloud region whose ALB availability zones are queried, e.g. ap-guangzhou. The alb 2025-10-30 DescribeZones API must be available in this region."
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
