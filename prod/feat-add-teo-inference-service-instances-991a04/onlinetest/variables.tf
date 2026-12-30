variable "region" {
  description = "Tencent Cloud region (TEO is a global service; the value is only used as the provider region)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

# --- dependency fields (filled in the "01 执行前置" dependency area) ---

variable "zone_id" {
  description = "ID of an existing TEO zone (site, e.g. zone-2fupw9gzme) under the executing account, used as the Required zone_id of the tencentcloud_teo_inference_service_instances query. Injected as TF_VAR_zone_id from the dependency area; only queried, never modified or deleted."
  type        = string
  default     = ""

  validation {
    condition     = var.zone_id == "" || length(trimspace(var.zone_id)) > 0
    error_message = "zone_id must be a non-empty TEO zone ID when provided."
  }
}

variable "service_id" {
  description = "ID of an existing TEO inference service (e.g. svc-xxxxxxxx) under the given zone, used as the Required service_id of the tencentcloud_teo_inference_service_instances query. Injected as TF_VAR_service_id from the dependency area; only queried, never modified or deleted."
  type        = string
  default     = ""

  validation {
    condition     = var.service_id == "" || length(trimspace(var.service_id)) > 0
    error_message = "service_id must be a non-empty inference service ID when provided."
  }
}

# --- business parameters: auto-generated valid defaults, no user input needed ---

variable "filter_status" {
  description = "Value of the documented `Status` filter of DescribeInferenceServiceInstances; one of Pending / Running / Succeeded / Failed / Unknown. Defaults to `Running`."
  type        = string
  default     = "Running"
}

variable "sort_by" {
  description = "Sort field of DescribeInferenceServiceInstances; the only documented value is `CreateTime`."
  type        = string
  default     = "CreateTime"
}

variable "sort_order" {
  description = "Sort order of DescribeInferenceServiceInstances; Asc or Desc. Defaults to `Asc` for the sorted-order case."
  type        = string
  default     = "Asc"
}
