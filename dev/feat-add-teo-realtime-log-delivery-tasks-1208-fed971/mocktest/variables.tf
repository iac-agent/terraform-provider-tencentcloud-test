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

variable "zone_id" {
  description = "Site ID (zone_id) used by every query of the mock test."
  type        = string
  default     = "zone-mock1208"
}

variable "task_name_pattern" {
  description = "Filter values of the task-name filter (fuzzy query)."
  type        = list(string)
  default     = ["tf-mock-task"]
}
