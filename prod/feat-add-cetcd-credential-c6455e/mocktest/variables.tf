variable "region" {
  description = "Tencent Cloud region (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
}

variable "secret_key" {
  description = "Tencent Cloud secret key (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
  sensitive   = true
}

variable "instance_id" {
  description = "etcd instance id used as the lookup key for the credentials ephemeral resource."
  type        = string
  default     = "etcd-mock0001"
}

variable "enable_live_lookup" {
  description = "When true the ephemeral resource is instantiated (live API call); keep false in offline mock tests."
  type        = bool
  default     = false
}
