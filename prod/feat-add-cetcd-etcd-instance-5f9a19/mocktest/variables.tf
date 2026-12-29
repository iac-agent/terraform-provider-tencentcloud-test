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

variable "instance_name" {
  description = "Name of the 'full' etcd instance under test."
  type        = string
  default     = "tf-mock-etcd"
}

variable "vpc_id" {
  description = "VPC of the 'full' etcd instance."
  type        = string
  default     = "vpc-mock0001"
}

variable "size" {
  description = "Number of etcd nodes (1, 3 or 5)."
  type        = number
  default     = 3
}

variable "description" {
  description = "Description of the 'full' etcd instance."
  type        = string
  default     = "created by terraform mock test"
}
