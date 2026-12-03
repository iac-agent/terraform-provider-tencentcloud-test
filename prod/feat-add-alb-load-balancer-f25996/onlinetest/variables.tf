variable "region" {
  description = "Tencent Cloud region where the ALB load balancer is created (the ALB 2025-10-30 API must be available in this region)."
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

variable "name_prefix" {
  description = "Prefix for the names of the VPC, subnets, security group and load balancers created by this test, e.g. `alb-tfagentflow2`. Every created object gets a fixed `-tfagentflow` suffix to avoid colliding with existing resources."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC created for this test. Must be a /16 inside 10.0.0.0/8, 172.16.0.0/12 or 192.168.0.0/16, e.g. `10.99.0.0/16`."
  type        = string
}

variable "subnet_cidrs" {
  description = "CIDR blocks of the two subnets created for this test, one per availability zone, e.g. `[\"10.99.1.0/24\", \"10.99.2.0/24\"]`. Each must be a subnet of var.vpc_cidr. Two zones are required because ALB needs at least two zones when the region supports two or more."
  type        = list(string)
}

variable "zone_ids" {
  description = "Two distinct availability zone ids used by the zone_mappings of the load balancers, e.g. `[\"ap-guangzhou-3\", \"ap-guangzhou-4\"]`. They must belong to var.region and support ALB; the ordering must match var.subnet_cidrs."
  type        = list(string)
}

variable "owner_uin" {
  description = "OwnerUin of the main account, used as the `ownerUin` tag value of the created load balancers so the update run can verify the tag set. Leave empty to use the OwnerUin of the execution credentials."
  type        = string
  default     = null
}
