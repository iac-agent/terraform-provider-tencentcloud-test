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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_custom_groups_1207 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "group_types" {
  description = "Comma separated custom group types used as the group_types filter of the data source, a non-empty subset of TLSFingerprint,UA,Referer, e.g. \"TLSFingerprint,UA\". Pass all three (TLSFingerprint,UA,Referer) to query every custom group of the site."
  type        = string

  validation {
    condition = alltrue([
      for group_type in split(",", var.group_types) :
      contains(["TLSFingerprint", "UA", "Referer"], trimspace(group_type))
    ])
    error_message = "group_types must be a non-empty comma separated list of TLSFingerprint, UA, Referer."
  }
}
