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
  description = "Site ID used by the mock test (Required argument of the data source)."
  type        = string
  default     = "zone-mock1207"
}

variable "group_id" {
  description = "IP group ID used by the mock test (Required argument of the data source)."
  type        = number
  default     = 38300
}
