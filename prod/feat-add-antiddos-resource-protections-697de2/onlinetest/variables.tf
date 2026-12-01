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

variable "protection_id" {
  description = "ID of the existing Anti-DDoS protection instance whose DDoS protection policy the online test manages (e.g. prot-3t4pafh3u10f). Must be owned by the credentials used at execution time and must be in `protecting` state. The test overwrites the sub-policies it declares (default_protection / ip_acl_rules / protocol_blocking / connection_protection), so do not point it at an instance whose policy has to be preserved."
  type        = string
}

variable "sensitivity_level" {
  description = "DDoS protection sensitivity written by the create run: `high` (high sensitivity), `medium` (medium sensitivity, the cloud default) or `low` (loose sensitivity). Must differ from `sensitivity_level_updated`."
  type        = string
}

variable "sensitivity_level_updated" {
  description = "DDoS protection sensitivity written by the update run (ModifyDDoSProtectionPolicy in place, same protection_id). Must differ from `sensitivity_level`, e.g. `low` when `sensitivity_level` is `medium`."
  type        = string
}

variable "ip_acl_drop_cidr" {
  description = "Single IPv4/IPv6 address or CIDR block written into the IP blocklist (action `drop`) rule of the protection instance. Prefer a reserved documentation range (e.g. 192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24) so no real traffic is dropped; the test inspects only this rule list, and it replaces the blocklist rules of the instance."
  type        = string
}
