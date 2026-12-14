variable "region" {
  description = "Tencent Cloud region used to call the Anti-DDoS (antiddos) 2025-09-03 endpoints (e.g. ap-guangzhou)."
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

variable "protection_name_prefix" {
  description = "Prefix of the Anti-DDoS protection instance name created by this test (e.g. `tfagentflow-antiddos`). A fixed `-tfagentflow` suffix is appended, and the second run block appends `-renamed` in front of it to exercise ModifyProtection. The resulting names must be unique within the main account, so keep the prefix unique per execution."
  type        = string
}

variable "protection_level" {
  description = "Protection level of the protection instance created by this test: `advanced` (enhanced protection) or `ultimate` (premium protection, only accepted when the current main account has already subscribed to an extension pack). It is RequiresReplace, so it is only set once by the test."
  type        = string
}

variable "protection_tag_key" {
  description = "Tag key of the single tag entry passed to CreateProtection. The pair (protection_tag_key + protection_tag_value) is created by this test through tencentcloud_tag and deleted again on destroy, so the key may be a common one such as `env`."
  type        = string
}

variable "protection_tag_value" {
  description = "Tag value of the single tag entry passed to CreateProtection. Together with protection_tag_key it must not exist yet in the account (the test creates it), e.g. `tfagentflow-4725`. It is also RequiresReplace, so it is only set once by the test."
  type        = string
}
