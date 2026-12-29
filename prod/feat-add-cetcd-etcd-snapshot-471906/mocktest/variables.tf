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
  description = "Id of the etcd instance (parent resource) that owns the 'full' snapshot."
  type        = string
  default     = "etcd-mock0001"
}

variable "snapshot_name" {
  description = "Name of the 'full' etcd snapshot."
  type        = string
  default     = "tf-mock-snapshot"
}

variable "backup_user" {
  description = "Backup user name of the 'full' etcd snapshot (optional CreateEtcdSnapshot input)."
  type        = string
  default     = "tf-mock-backup-user"
}

variable "backup_password" {
  description = "Backup password of the 'full' etcd snapshot (optional, sensitive CreateEtcdSnapshot input)."
  type        = string
  default     = "tf-mock-backup-pass"
  sensitive   = true
}
