variable "region" {
  description = "Tencent Cloud region of the ALB target group. Defaults to ap-guangzhou; override when the target group lives elsewhere."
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
  description = "ID of an existing ALB target group (format lbtg-xxxxxxxx) owned by the execution credentials and living in var.region. The data source only reads it, so nothing is created or destroyed by this test."
  type        = string
}

variable "filter_name" {
  description = "Name of the filter used by the filtered query: TargetId (effective for Instance-type target groups, values are ins-xxxxxxxx / eni-xxxxxxxx) or TargetIp (effective for Ip-type target groups, values are backend IPs)."
  type        = string
  default     = "TargetId"
}

variable "filter_values" {
  description = "Values of the filtered query, comma separated (e.g. ins-abc12345,ins-def67890 for TargetId or 10.0.1.15,10.0.1.16 for TargetIp). They must exist in the target group given by target_group_id."
  type        = string
}
