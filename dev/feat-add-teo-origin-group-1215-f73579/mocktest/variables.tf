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
  description = "Site ID used by the mock test (query input of the data source)."
  type        = string
  default     = "zone-mock1215-var"
}

variable "filters" {
  description = "Filter conditions used by the mock test (Optional query input of the data source)."
  type = list(object({
    name   = string
    values = list(string)
    fuzzy  = optional(bool)
  }))
  default = [
    {
      name   = "origin-group-id"
      values = ["origin-mock0001"]
      fuzzy  = false
    }
  ]
}
