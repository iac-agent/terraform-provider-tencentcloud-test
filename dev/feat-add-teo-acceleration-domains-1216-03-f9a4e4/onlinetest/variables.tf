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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_acceleration_domains_1216_03 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "domain_name_filter" {
  description = "Value of the domain-name filter used by the filtered query (an optional filter of DescribeAccelerationDomains). May match zero or more acceleration domains of the site; the assertions only require every returned domain to be present in the unfiltered result of the same site."
  type        = string

  validation {
    condition     = length(trimspace(var.domain_name_filter)) > 0 && length(var.domain_name_filter) <= 200
    error_message = "domain_name_filter must be a non-empty string (Filters.Values limit is 20 entries, each value non-empty)."
  }
}

variable "origin_type_filter" {
  description = "Value of the origin-type filter used by the second filtered query (documented values: IP_DOMAIN, COS, AWS_S3, ORIGIN_GROUP, VOD, SPACE, LB). Defaults to IP_DOMAIN, the most common origin type."
  type        = string
  default     = "IP_DOMAIN"

  validation {
    condition     = contains(["IP_DOMAIN", "COS", "AWS_S3", "ORIGIN_GROUP", "VOD", "SPACE", "LB"], var.origin_type_filter)
    error_message = "origin_type_filter must be one of the documented OriginType values: IP_DOMAIN, COS, AWS_S3, ORIGIN_GROUP, VOD, SPACE, LB."
  }
}

variable "order" {
  description = "Sort field of the query (documented values: created_on, domain-name). Defaults to domain-name."
  type        = string
  default     = "domain-name"

  validation {
    condition     = contains(["created_on", "domain-name"], var.order)
    error_message = "order must be one of the documented values: created_on, domain-name."
  }
}

variable "direction" {
  description = "Sort direction of the query (documented values: asc, desc). Defaults to asc."
  type        = string
  default     = "asc"

  validation {
    condition     = contains(["asc", "desc"], var.direction)
    error_message = "direction must be one of the documented values: asc, desc."
  }
}

variable "match" {
  description = "Match mode of multiple filters (documented values: all, any). Defaults to all."
  type        = string
  default     = "all"

  validation {
    condition     = contains(["all", "any"], var.match)
    error_message = "match must be one of the documented values: all, any."
  }
}
