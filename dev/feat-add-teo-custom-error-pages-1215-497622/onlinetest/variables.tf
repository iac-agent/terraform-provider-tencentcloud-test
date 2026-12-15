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

variable "zone_id" {
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_custom_error_pages_1215 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "content_type_filter" {
  description = "Value of the content-type filter used by the filtered query: one of text/html, application/json, text/plain, text/xml. The assertions require every returned error page to carry this content type."
  type        = string

  validation {
    condition     = contains(["text/html", "application/json", "text/plain", "text/xml"], var.content_type_filter)
    error_message = "content_type_filter must be one of text/html, application/json, text/plain or text/xml."
  }
}
