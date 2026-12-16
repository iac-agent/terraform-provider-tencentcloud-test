variable "region" {
  description = "Tencent Cloud region used by the provider block, e.g. ap-guangzhou. TEO is a global service, the region only selects the API endpoint."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "zone_name" {
  description = "EdgeOne site name (domain) owned by the execution credentials, e.g. example.com. It is the value of the Required zone-name filter of tencentcloud_teo_identifications_1215 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$", var.zone_name))
    error_message = "zone_name must be a site name such as example.com."
  }
}
