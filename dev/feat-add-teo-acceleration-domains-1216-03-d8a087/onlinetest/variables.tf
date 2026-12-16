variable "region" {
  description = "Tencent Cloud region used by the provider block, e.g. ap-guangzhou. TEO is a global service, the region only selects the API endpoint."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time, never committed)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time, never committed)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "zone_id" {
  description = "ID of the EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_acceleration_domains_1216_03 and is only queried, never modified. Supplied from the '01 execution prerequisites' dependency area (injected as TF_VAR_zone_id), left empty only when the site has to be picked manually."
  type        = string
  default     = ""

  validation {
    condition     = var.zone_id == "" || can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx when provided."
  }
}
