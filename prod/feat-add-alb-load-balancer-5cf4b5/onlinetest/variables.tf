variable "region" {
  description = "Tencent Cloud region where the ALB load balancer is created (ALB v20251030 must be available in this region)."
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
  description = "Prefix for the names of the VPC, subnets and load balancer created by this test, e.g. `alb-tfagentflow`. All created objects get a fixed `-tfagentflow` suffix to avoid collisions with existing resources."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC created for this test. Must be a /16 inside 10.0.0.0/8, 172.16.0.0/12 or 192.168.0.0/16, e.g. `10.99.0.0/16`."
  type        = string
}

variable "subnet_cidrs" {
  description = "CIDR blocks of the two subnets created for this test, one per availability zone. Each must be a subnet of vpc_cidr, e.g. `[\"10.99.1.0/24\", \"10.99.2.0/24\"]`. Two zones are required because ALB needs at least two zones when the region supports two or more."
  type        = list(string)
}

variable "zone_ids" {
  description = "Two distinct availability zone ids used by the zone_mappings of the load balancer, e.g. `[\"ap-guangzhou-3\", \"ap-guangzhou-4\"]`. They must belong to var.region and support ALB."
  type        = list(string)
}

variable "address_type" {
  description = "Network address type of the load balancer: `Internet` (public IP) or `Intranet` (private IP only)."
  type        = string
  default     = "Internet"
}

variable "address_ip_version" {
  description = "IP address version of the load balancer, `IPv4` or `IPv6`."
  type        = string
  default     = "IPv4"
}
