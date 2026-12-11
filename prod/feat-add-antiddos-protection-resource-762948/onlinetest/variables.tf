variable "region" {
  description = "Tencent Cloud region used by the provider. The protection instance (protection_id) and the EIP created by this test must both live in this region."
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
  description = "ID of the Anti-DDoS protection instance the resource is bound to (format bgp-xxxxxxxx). It must be owned by the executing credentials, live in var.region and still have a free protection slot. The test only appends this one binding and removes it again on destroy — the instance itself is never modified or deleted."
  type        = string
}

variable "name_prefix" {
  description = "Prefix of the name of the EIP created by this test as the protected resource, e.g. `antiddos-tfagentflow`. A fixed `-tfagentflow` suffix is appended so the EIP can never collide with an existing one. The EIP is released on destroy."
  type        = string
}

variable "owner_uin" {
  description = "OwnerUin of the main account, used in the six-part qcs:: identifier of the protected EIP. Leave empty to use the OwnerUin of the execution credentials (data.tencentcloud_user_info)."
  type        = string
  default     = null
}
