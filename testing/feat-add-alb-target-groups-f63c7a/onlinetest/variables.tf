variable "region" {
  description = "Tencent Cloud region queried by the data source (the ALB 2025-10-30 API must be available in this region). Defaults to ap-guangzhou."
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

variable "target_group_id" {
  description = "ID of an existing ALB target group (format `lbtg-xxxxxxxx`) owned by the executing account and living in var.region, e.g. `lbtg-0zrnc9qa`. The data source under test is READ-ONLY: the target group is only queried through DescribeTargetGroups (unfiltered, by `target_group_ids` and by `filters`), it is never created, modified or deleted by this configuration."
  type        = string
}

variable "filter_protocol" {
  description = "Value used by the `Protocol` entry of the `filters` query input: `HTTP` (API default), `HTTPS`, `GRPC` or `GRPCS`. Defaults to `HTTP`; the assertions are written so that a target group with another protocol simply falls outside the filtered result set."
  type        = string
  default     = "HTTP"
}
