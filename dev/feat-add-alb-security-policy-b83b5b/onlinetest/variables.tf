variable "region" {
  description = "Tencent Cloud region where the ALB security policy is created, e.g. ap-guangzhou. The alb 2025-10-30 APIs must be available in this region."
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

variable "security_policy_name" {
  description = "Name of the security policy to create. Must be 2~128 characters, start with an English letter or a Chinese character, and may contain English letters, Chinese characters, digits, periods (.), underscores (_) and hyphens (-). Example: tf-agentflow-sp. A '-upd' suffix is appended by the update run of the online test."
  type        = string
}

variable "tls_versions" {
  description = "TLS protocol versions the security policy supports, subset of [\"TLSv1.0\", \"TLSv1.1\", \"TLSv1.2\", \"TLSv1.3\"]. Example: [\"TLSv1.2\"]. Recommended: at least TLSv1.2, prefer adding TLSv1.3."
  type        = list(string)

  validation {
    condition = length(var.tls_versions) > 0 && alltrue([
      for v in var.tls_versions : contains(["TLSv1.0", "TLSv1.1", "TLSv1.2", "TLSv1.3"], v)
    ])
    error_message = "tls_versions must be a non-empty subset of TLSv1.0/TLSv1.1/TLSv1.2/TLSv1.3."
  }
}

variable "ciphers" {
  description = "Cipher suites the security policy supports. Every value must be offered by at least one of the configured tls_versions (query them with the tencentcloud_alb_security_policy_capabilities data source). Example: [\"ECDHE-RSA-AES128-GCM-SHA256\"]. If tls_versions contains TLSv1.3 the TLSv1.3 exclusive suites may be omitted (the system completes them), otherwise all of them must be listed."
  type        = list(string)

  validation {
    condition     = length(var.ciphers) > 0
    error_message = "ciphers must contain at least one cipher suite."
  }
}

variable "tag_key" {
  description = "Key of the tag attached to the security policy. Example: env."
  type        = string
}

variable "tag_value" {
  description = "Value of the tag attached to the security policy. Example: test."
  type        = string
}
