variable "region" {
  description = "Tencent Cloud region used for the WAF query (WAF v20180125 must be available in this region). Safe default: ap-guangzhou."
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

variable "page_id" {
  description = "ID of an existing WAF custom page owned by the execution credentials (format: numeric string such as 1765432101). It is the Required page_id argument of the tencentcloud_waf_custom_page_rule data source and is only queried, never modified or deleted. Supplied from the '01 execution prerequisites' dependency area (injected as TF_VAR_page_id)."
  type        = string
  default     = ""

  validation {
    condition     = var.page_id == "" || length(trimspace(var.page_id)) > 0
    error_message = "page_id must be a non-empty custom page ID when provided."
  }
}
