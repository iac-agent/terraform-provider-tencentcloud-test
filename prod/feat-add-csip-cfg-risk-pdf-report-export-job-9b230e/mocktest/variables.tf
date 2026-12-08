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

# Action configuration variables, so different runs can exercise the optional
# attributes as set or omitted against the provider schema.

variable "standard_id" {
  description = "Compliance standard ID (Required)."
  type        = number
  default     = 100646
}

variable "member_id" {
  type    = list(string)
  default = null
}

variable "filters" {
  type = list(object({
    name        = optional(string)
    values      = optional(list(string))
    exact_match = optional(string)
  }))
  default = null
}

variable "limit" {
  type    = number
  default = null
}

variable "offset" {
  type    = number
  default = null
}

variable "order" {
  type    = string
  default = null
}

variable "by" {
  type    = string
  default = null
}

variable "asset_tag_ids" {
  type    = list(number)
  default = null
}

variable "invoke_timeout" {
  description = "Timeout for the invoke operation, e.g. 15m."
  type        = string
  default     = "15m"
}
