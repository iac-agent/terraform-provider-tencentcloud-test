variable "region" {
  description = "Tencent Cloud region where the TDSQL-C for MySQL (tdmysql) instances live (e.g. ap-guangzhou)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "source_instance_id" {
  description = "ID of an existing running TDSQL-C for MySQL (tdsqlc-xxxxxx) instance to clone from. Must belong to the account of the execution credentials and have a recoverable backup at var.recover_time."
  type        = string
}

variable "zone" {
  description = "Availability zone where the clone instance is created (e.g. ap-guangzhou-3); must be a tdmysql-supported zone in var.region."
  type        = string
}

variable "vpc_id" {
  description = "VPC id the clone instance is placed into (e.g. vpc-xxxxxx); must live in var.region."
  type        = string
}

variable "subnet_id" {
  description = "Subnet id the clone instance is placed into (e.g. subnet-xxxxxx); must belong to var.vpc_id."
  type        = string
}

variable "spec_code" {
  description = "Purchase specification of the clone instance (e.g. c4s4.2xlarge); must be a valid tdmysql spec in var.zone."
  type        = string
}

variable "disk" {
  description = "Storage node disk capacity in GB for the clone instance (minimum depends on the spec, e.g. 200)."
  type        = number
}

variable "storage_node_num" {
  description = "Number of storage nodes for the clone instance (e.g. 2)."
  type        = number
}

variable "instance_name_prefix" {
  description = "Prefix of the clone instance name created by the online test: the create run uses '<prefix>-initial' (e.g. tfagentflow gives tfagentflow-initial; 1-60 chars)."
  type        = string
}

variable "instance_name_renamed" {
  description = "New instance name applied by the update run through ModifyInstanceName (e.g. tfagentflow_renamed; 1-60 chars)."
  type        = string
  default     = "tfagentflow_renamed"
}

variable "recover_time" {
  description = "Recovery time point the clone is taken from, format 'YYYY-MM-DD HH:mm:ss' (e.g. '2025-06-01 12:00:00'); must be within the source instance's recoverable window."
  type        = string
}

variable "create_version" {
  description = "MySQL version of the clone instance (e.g. 8.0)."
  type        = string
}
