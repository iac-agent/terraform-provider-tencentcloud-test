variable "region" {
  description = "Tencent Cloud region where the WAF custom block page is managed (WAF v20180125 must be available in this region)."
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

variable "page_name" {
  description = "Displayed name of the WAF custom block page created by this test (at most 30 characters). Defaults to a unique per-task name so it never collides with existing pages."
  type        = string
  default     = "ai-online-6o11LC"
}

variable "page_desc" {
  description = "Description of the WAF custom block page created by this test."
  type        = string
  default     = "created by terraform online test"
}
