variable "region" {
  description = "Tencent Cloud region for the online tests (e.g. ap-guangzhou)."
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

variable "quota_types" {
  description = "List of ALB quota types to query, e.g. [\"alb_quota_loadbalancers_num\", \"alb_quota_targetgroups_num\"]. See DescribeQuota QuotaTypes enum."
  type        = list(string)
}

variable "display_fields" {
  description = "Extra usage fields to return; supported values are \"used\" and \"available\"."
  type        = list(string)
  default     = ["used", "available"]
}

variable "resource_ids" {
  description = "Optional resource IDs (ALB instance / listener / target group id) for resource-level quotas. Leave empty for account/region level quotas."
  type        = list(string)
  default     = []
}
