variable "region" {
  description = "Tencent Cloud region used by the provider block, e.g. ap-guangzhou. TEO itself is a global service, the region only selects the API endpoint. Safe default: ap-guangzhou."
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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). The edge function is created under and deleted from this site; the site itself is only used as a container and is never modified or deleted. Supplied from the '01 execution prerequisites' dependency area (injected as TF_VAR_zone_id)."
  type        = string
  default     = ""

  validation {
    condition     = var.zone_id == "" || can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx when provided."
  }
}

variable "function_name" {
  description = "Name of the edge function created by this case, e.g. tfagentflow-1217-a1b2. Only lowercase letters, digits and hyphens, must start and end with a letter or digit, max 30 characters. It is immutable (RequiresReplace) and must be unique inside the site, so add a unique suffix of your own."
  type        = string
  default     = ""

  validation {
    condition     = var.function_name == "" || can(regex("^[a-z0-9]([a-z0-9-]{0,28}[a-z0-9])?$", var.function_name))
    error_message = "function_name must be 1-30 characters of lowercase letters, digits or hyphens, starting and ending with a letter or digit."
  }
}

variable "function_content" {
  description = "JavaScript body of the edge function (max 5 MB), e.g. addEventListener('fetch', event => { event.respondWith(new Response('hello from tfagentflow')) }). Used by the create step; the update run block appends a marker comment to exercise ModifyFunction in place."
  type        = string
  default     = ""

  validation {
    condition     = length(var.function_content) <= 5000000
    error_message = "function_content must not exceed the 5 MB documentation limit."
  }
}

variable "function_remark" {
  description = "Description of the edge function, max 60 characters, e.g. created by terraform online test. The update run block appends a marker to it, so keep it at most 50 characters."
  type        = string
  default     = ""

  validation {
    condition     = length(var.function_remark) <= 50
    error_message = "function_remark must be at most 50 characters; the update step appends a marker and the API limit is 60."
  }
}

variable "simulate_update" {
  description = "Internal switch flipped by the update run block of the online test so the same configuration keeps a stable function name / zone_id while content and remark change in place (ModifyFunction). Leave it at false."
  type        = bool
  default     = false
}
