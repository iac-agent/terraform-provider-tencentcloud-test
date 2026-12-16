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
  description = "Site ID (Required input of the data source)."
  type        = string
  default     = "zone-mock1216-vars"
}

variable "filters" {
  description = "Query condition filters (Optional input of the data source)."
  type = list(object({
    name   = string
    values = list(string)
    fuzzy  = optional(bool)
  }))
  default = [
    {
      name   = "domain-name"
      values = ["vars-mock1216.example.com"]
      fuzzy  = false
    }
  ]
}
