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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). The case creates its own edge function inside this site and queries it back with tencentcloud_teo_functions_1215_01; the site itself is only used as a container and is never modified or deleted."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "function_name" {
  description = "Name of the edge function created by the case to be queried through tencentcloud_teo_functions_1215_01, e.g. tfagentflow-1215-a1b2. Only lowercase letters, digits and hyphens, must start and end with a letter or digit, max 30 characters. It is immutable after creation and must be unique inside the site, so add a unique suffix of your own."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,28}[a-z0-9])?$", var.function_name))
    error_message = "function_name must be 1-30 characters of lowercase letters, digits or hyphens, starting and ending with a letter or digit."
  }
}

variable "function_content" {
  description = "JavaScript body of the edge function (max 5 MB), e.g. addEventListener('fetch', event => { event.respondWith(new Response('hello from tfagentflow')) })."
  type        = string
}

variable "function_remark" {
  description = "Description of the edge function, max 60 characters, e.g. created by terraform online test. The second run block overrides it to exercise the in-place update path of the queried function."
  type        = string

  validation {
    condition     = length(var.function_remark) <= 50
    error_message = "function_remark must be at most 50 characters; the update step appends a marker to it and the API limit is 60."
  }
}

variable "simulate_update" {
  description = "Internal switch flipped by the update run block of the online test so the same configuration keeps a stable function name while remark changes in place (ModifyFunction). Leave it at false."
  type        = bool
  default     = false
}
