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
  description = "Prefix of the Anti-DDoS protection instance names created by the online test. The test creates '<prefix>-basic' (only the required attribute) and '<prefix>-tagged' (every writable attribute), then renames both to '<prefix>-renamed-basic' / '<prefix>-renamed-tagged' to cover ModifyProtection (e.g. tfagentflow-4725 gives tfagentflow-4725-basic). Protection instance names must be unique within the main account, so keep the prefix unique per execution."
  type        = string
}

variable "protection_level" {
  description = "Protection level of the fully configured protection instance: `advanced` (enhanced protection) or `ultimate` (premium protection, only usable when the current main account has already subscribed to an extension pack). The minimal instance leaves the attribute unset."
  type        = string
}

variable "protection_tag_key" {
  description = "Tag key attached to the fully configured protection instance. The pair (key + protection_tag_value) is created by this test through tencentcloud_tag before it is passed to CreateProtection, and is deleted again on destroy."
  type        = string
  default     = "owner"
}

variable "protection_tag_value" {
  description = "Tag value attached to the fully configured protection instance (paired with protection_tag_key). Use a value that is not used by other resources in the account yet (e.g. tfagentflow-tag-4725)."
  type        = string
}
