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
  default     = "zone-mock121603"
}

variable "order" {
  description = "Sort field used by the mock test (Optional argument: created_on | domain-name)."
  type        = string
  default     = "domain-name"
}

variable "direction" {
  description = "Sort direction used by the mock test (Optional argument: asc | desc)."
  type        = string
  default     = "desc"
}

variable "match" {
  description = "Match mode used by the mock test (Optional argument: all | any)."
  type        = string
  default     = "any"
}

variable "filter_values" {
  description = "Filter values used by the mock test (list(string) inside filters)."
  type        = list(string)
  default     = ["mock121603.example.com"]
}
