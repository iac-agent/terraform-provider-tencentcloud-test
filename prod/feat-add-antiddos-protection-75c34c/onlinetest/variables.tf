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
  description = "Prefix of the Anti-DDoS protection instance names created by the online test. Final names are '<prefix>-basic' and '<prefix>-tagged', and the update run renames them to '<prefix>-renamed-basic' / '<prefix>-renamed-tagged' (e.g. tfagentflow-4725 gives tfagentflow-4725-basic). Protection instance names must be unique within the main account, so keep the prefix unique per execution."
  type        = string
}

variable "protection_level" {
  description = "Protection level of the fully configured protection instance: `advanced` (enhanced protection) or `ultimate` (premium protection, only usable when the main account has already subscribed to an extension pack, e.g. advanced)."
  type        = string
  default     = "advanced"
}

variable "protection_tag_value" {
  description = "Tag value of the `owner` tag used by the online test. The test first creates the tag pair (`owner` + this value) through tencentcloud_tag, then attaches it to the protection instance. Use a value that does not exist yet under tag key `owner` in the account (e.g. tfagentflow-tag-4725)."
  type        = string
}
