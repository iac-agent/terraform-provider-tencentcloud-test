variable "region" {
  description = "Tencent Cloud region where the standby instance and its primary instance live (e.g. ap-guangzhou)."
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

variable "primary_instance_id" {
  description = "ID of an existing running TDSQL Boundless (tdmysql) primary instance (e.g. tdsqlc-xxxxxxxx) that the online test creates the standby (disaster recovery) instance for. It must belong to the executing account and be healthy; the primary_region/primary zone must be reachable from var.region."
  type        = string
}

variable "zone" {
  description = "Availability zone where the standby instance is created (e.g. ap-guangzhou-3)."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the standby instance is deployed into (e.g. vpc-xxxxxxxx). The VPC must exist in var.region and be reachable by the standby instance."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet (inside var.vpc_id) the standby instance is deployed into (e.g. subnet-xxxxxxxx)."
  type        = string
}

variable "spec_code" {
  description = "Purchase spec code of the standby instance (e.g. TDSQL-C4G384D2). Must be a valid tdmysql spec returned by tencentcloud_tdmysql_specs in var.zone."
  type        = string
}

variable "disk" {
  description = "Disk capacity of the storage nodes, in GB (e.g. 100)."
  type        = number
  default     = 100
}

variable "storage_node_num" {
  description = "Number of storage nodes of the standby instance (e.g. 2)."
  type        = number
  default     = 2
}

variable "replications" {
  description = "Number of storage node replicas, up to 5 and odd (e.g. 3)."
  type        = number
  default     = 3
}

variable "instance_name" {
  description = "Name of the standby instance created by the online test, 1-60 characters (Chinese/English letters, digits, - and _). A fixed -tfagentflow suffix is appended to avoid colliding with existing instances."
  type        = string
  default     = "tf-agentflow-standby"
}

variable "vport" {
  description = "Custom access port of the standby instance (e.g. 3306); it is changed in the update run through ModifyDBInstanceVPort."
  type        = number
  default     = 3306
}

variable "vport_updated" {
  description = "New port applied by the update run through ModifyDBInstanceVPort (e.g. 3307). Must differ from var.vport."
  type        = number
  default     = 3307
}
