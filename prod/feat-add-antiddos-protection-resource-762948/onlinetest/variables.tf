variable "region" {
  description = "Tencent Cloud region used by the provider (the protection instance and the protected resource must both be addressable from it)."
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

variable "protection_id" {
  description = "ID of an existing Anti-DDoS protection instance (format bgp-xxxxxxxx) that the resource is bound to. Must be owned by the executing credentials and must still have a free protection slot; the test only appends the binding below and removes it again on destroy."
  type        = string
}

variable "protected_resource" {
  description = "Six-part qcs:: identifier of the cloud resource to be protected, e.g. EIP `qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-xxxxxxxx`, CVM `qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-xxxxxxxx`, CLB `qcs::clb:ap-guangzhou:uin/100000000001:clb/lb-xxxxxxxx`, WAF `qcs::waf:ap-guangzhou:uin/100000000001:waf/waf-xxxxxxxx`. Must belong to the executing credentials and must not already be protected by another protection instance unless conflict_strategy is FORCE."
  type        = string
}
