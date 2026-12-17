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
  description = "Zone ID used by the variable-wired query."
  type        = string
  default     = "zone-mock121603-vars"
}

variable "filter_values" {
  description = "Filter values wired through variables."
  type        = list(string)
  default     = ["mock121603.example.com"]
}
