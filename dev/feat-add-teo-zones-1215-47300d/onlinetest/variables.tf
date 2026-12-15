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

variable "filter_name" {
  description = "Optional EdgeOne site name used as the value of the site-name filter of tencentcloud_teo_zones_1215. Leave it empty (null) to derive it from the first site returned by the unfiltered query of the same credentials (default source). It is only queried, never modified."
  type        = string
  default     = null

  validation {
    condition     = var.filter_name == null ? true : can(regex("^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$", var.filter_name))
    error_message = "filter_name must be a site name such as example.com, or left empty / null."
  }
}
