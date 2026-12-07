variable "region" {
  description = "Tencent Cloud region of the existing ALB target group (the ALB 2025-10-30 API must be available in this region)."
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
  description = "ID of an existing ALB target group (format `lbtg-xxxxxxxx`) owned by the executing account and living in var.region. The target group backend type must be `Instance`: the provider resolves the cloud-side target id (CVM/ENI id) from the DescribeTargetGroupTargets read-back, which only returns TargetId for Instance-type target groups. Only the single target below is added/removed by this test; the target group itself is neither created nor modified otherwise."
  type        = string
}

variable "target_ip" {
  description = "Private IP of the backend service to add to the target group, e.g. `10.0.1.16`. For an `Instance` target group this must be the primary or a secondary private IP of an ENI (CVM) that belongs to the same VPC as the target group."
  type        = string
}

variable "target_port" {
  description = "Backend port of the target, 1~65535, e.g. `8080`. The port only needs to be free in the target group; the backend service does not have to listen on it for the target to be added."
  type        = number
}

variable "weight" {
  description = "Weight of the target, 0~100. Defaults to 20 (away from the API default 10) so the read-back assertion is meaningful."
  type        = number
  default     = 20
}
