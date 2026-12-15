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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_multi_path_gateways_1215 and is never modified or deleted."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "gateway_name_prefix" {
  description = "Prefix of the multi-path gateway name created by this case to be queried back through tencentcloud_teo_multi_path_gateways_1215. A unique 10-digit timestamp suffix (MMDDhhmmss) is appended automatically; EdgeOne limits a gateway name to 16 characters, so the prefix must be 1-6 characters, e.g. tfagent."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,5}$", var.gateway_name_prefix))
    error_message = "gateway_name_prefix must be 1-6 characters of letters, digits or '-' (a 10-digit timestamp suffix is appended, the cloud gateway name is limited to 16 characters)."
  }
}
