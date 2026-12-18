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
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). The edge function is created under and deleted from this site; the site itself is only used as a container and is never modified or deleted. Supplied from the '01 execution prerequisites' dependency area (injected as TF_VAR_zone_id), so it intentionally has no default value here."
  type        = string
  default     = ""

  validation {
    condition     = var.zone_id == "" || can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx when provided."
  }
}

variable "function_name" {
  description = "Name of the edge function created by this case. Only lowercase letters, digits and hyphens, must start and end with a letter or digit, max 30 characters. It is immutable (RequiresReplace) and must be unique inside the site; the default carries a task-unique suffix and needs no user input."
  type        = string
  default     = "ai-online-121701"

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,28}[a-z0-9])?$", var.function_name))
    error_message = "function_name must be 1-30 characters of lowercase letters, digits or hyphens, starting and ending with a letter or digit."
  }
}

variable "function_content" {
  description = "JavaScript body of the edge function (max 5 MB). Default is a minimal valid EdgeOne fetch handler; the update run block appends a marker comment to it to exercise ModifyFunction in place."
  type        = string
  default     = "addEventListener('fetch', event => { event.respondWith(new Response('hello from ai-online')); });"

  validation {
    condition     = length(var.function_content) > 0 && length(var.function_content) <= 5000000
    error_message = "function_content must be non-empty and must not exceed the 5 MB documentation limit."
  }
}

variable "function_remark" {
  description = "Description of the edge function, max 60 characters; the update run block appends \" (v2)\" so the default stays within 50 characters."
  type        = string
  default     = "created by terraform online test"

  validation {
    condition     = length(var.function_remark) > 0 && length(var.function_remark) <= 50
    error_message = "function_remark must be non-empty and at most 50 characters; the update step appends a marker and the API limit is 60."
  }
}

variable "simulate_update" {
  description = "Internal switch flipped by the update run block of the online test so the same configuration keeps a stable function name / zone_id while content and remark change in place (ModifyFunction). Leave it at false."
  type        = bool
  default     = false
}
