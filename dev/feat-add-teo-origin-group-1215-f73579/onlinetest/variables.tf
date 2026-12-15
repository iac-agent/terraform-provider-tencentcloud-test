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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). The online case creates its own origin group inside this site and queries it back with tencentcloud_teo_origin_group_1215; the site itself is only used as a container and never modified or deleted."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "origin_group_name_prefix" {
  description = "Prefix of the origin group name created by the case to be queried by tencentcloud_teo_origin_group_1215. A unique timestamp suffix is appended automatically, e.g. tfagentflow-og."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9_-]{0,40}$", var.origin_group_name_prefix))
    error_message = "origin_group_name_prefix must be 1-41 characters of letters, digits, '-' or '_' (the unique suffix is appended on top of it)."
  }
}
