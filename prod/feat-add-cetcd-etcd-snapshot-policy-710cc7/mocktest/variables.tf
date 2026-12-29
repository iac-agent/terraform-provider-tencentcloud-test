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
  description = "etcd instance id the 'full' snapshot policy belongs to."
  type        = string
  default     = "etcd-mock0001"
}

variable "snapshot_policy_name" {
  description = "Name of the 'full' snapshot policy."
  type        = string
  default     = "tf-mock-policy-full"
}

variable "backup_interval" {
  description = "Backup interval in seconds of the 'full' snapshot policy."
  type        = number
  default     = 86400
}

variable "max_backup_count" {
  description = "Maximum number of backups kept by the 'full' snapshot policy."
  type        = number
  default     = 7
}

variable "cos_bucket_name" {
  description = "COS bucket name used by the 'full' snapshot policy."
  type        = string
  default     = "tf-mock-bucket"
}
