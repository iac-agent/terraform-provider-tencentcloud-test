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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_functions_1215 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "function_name_keyword" {
  description = "Keyword used as the value of the name filter (fuzzy match on function name), e.g. tfagentflow. May match zero or more functions of the site; the test only asserts that the filtered result is a subset of the unfiltered result."
  type        = string

  validation {
    condition     = length(trimspace(var.function_name_keyword)) > 0 && length(var.function_name_keyword) <= 20
    error_message = "function_name_keyword must be a non-empty string of at most 20 characters (Filters.Values limit is 20)."
  }
}
