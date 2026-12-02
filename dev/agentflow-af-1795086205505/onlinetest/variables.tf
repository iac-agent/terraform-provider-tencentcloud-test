variable "region" {
  description = "Tencent Cloud region where the TEO zone resides, e.g. left blank to use the global TEO endpoint default."
  type        = string
  default     = ""
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time, never committed)."
  type        = string
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "zone_id" {
  description = "ID of the TEO zone that hosts the inference service, e.g. zone-3v0yhgt4m1z9."
  type        = string
}

variable "service_id" {
  description = "ID of the target inference service under the zone, e.g. inf-vs06pb1cdz61."
  type        = string
}

variable "domain" {
  description = "Inference domain to create under the service. Must be a domain already owned/verified by the TEO zone (it is added to the zone, not registered new), e.g. test-ai.eo.cn."
  type        = string
}

variable "auth_switch" {
  description = "Inference task request authentication switch. Valid values: On, Off."
  type        = string
  default     = "On"
}
