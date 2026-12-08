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
  description = "Site id used by the mock configuration (no real API call is made)."
  type        = string
  default     = "zone-2qtuhspy7cr6"
}

variable "function_id" {
  description = "Edge function id used by the mock configuration (no real API call is made)."
  type        = string
  default     = "ef-txx7fnua"
}
