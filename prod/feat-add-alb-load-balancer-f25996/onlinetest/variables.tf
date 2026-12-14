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
  description = "Prefix for the names of the VPC, subnets, security groups and load balancers created by this test, e.g. `alb-tfagentflow2`. Every created object gets a fixed `-tfagentflow` suffix so the test can never collide with an existing resource of the executing account."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,40}$", var.name_prefix))
    error_message = "name_prefix must be 1-41 characters long and may only contain letters, digits and hyphens (it becomes part of VPC / subnet / security group / load balancer names)."
  }
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC created for this test. Must be a /16 inside 10.0.0.0/8, 172.16.0.0/12 or 192.168.0.0/16, e.g. `10.99.0.0/16`."
  type        = string
}

variable "subnet_cidrs" {
  description = "CIDR blocks of the two subnets created for this test, comma separated and ordered the same way as `zone_ids`, e.g. `10.99.1.0/24,10.99.2.0/24`. Each block must be part of `vpc_cidr`. Two zones are required because ALB needs at least two availability zones when the region supports two or more."
  type        = string

  validation {
    condition     = length([for c in split(",", var.subnet_cidrs) : trimspace(c) if trimspace(c) != ""]) == 2
    error_message = "subnet_cidrs must contain exactly two comma separated CIDR blocks, e.g. 10.99.1.0/24,10.99.2.0/24."
  }
}

variable "zone_ids" {
  description = "Two distinct availability zone ids used by the zone_mappings of the load balancers, comma separated, e.g. `ap-guangzhou-3,ap-guangzhou-4`. They must belong to `region` and support ALB; the ordering must match `subnet_cidrs` (the i-th subnet is created in the i-th zone)."
  type        = string

  validation {
    condition     = length([for z in split(",", var.zone_ids) : trimspace(z) if trimspace(z) != ""]) == 2
    error_message = "zone_ids must contain exactly two comma separated availability zone ids, e.g. ap-guangzhou-3,ap-guangzhou-4."
  }
}

variable "owner_uin" {
  description = "OwnerUin of the main account, used as the `ownerUin` tag value of the created load balancers so the test can verify the tag set. Leave empty to use the OwnerUin of the execution credentials."
  type        = string
  default     = null
}

variable "charge_type" {
  description = "Billing type of the created load balancers (only `POSTPAID_BY_HOUR`, i.e. pay as you go, is supported by the ALB 2025-10-30 API)."
  type        = string
  default     = "POSTPAID_BY_HOUR"
}

variable "address_ip_version" {
  description = "IP address version of the Internet-facing load balancer, `IPv4` or `IPv6`."
  type        = string
  default     = "IPv4"
}

variable "internet_address_type" {
  description = "EIP address type of the Internet-facing load balancer: `EIP` (regular elastic public IP), `AntiDDoSEIP`, `AnycastEIP`, `HighQualityEIP` or `ResidentialEIP`."
  type        = string
  default     = "EIP"
}

variable "internet_name_suffix" {
  description = "Suffix appended to the name of the Internet-facing load balancer. It is empty for the create run and set to `-renamed` by the update run so the in-place ModifyLoadBalancerAttributes rename path is exercised."
  type        = string
  default     = ""
}

variable "bind_extra_security_group" {
  description = "When true the Internet-facing load balancer binds a second security group, exercising the in-place SetLoadBalancerSecurityGroups update path."
  type        = bool
  default     = false
}
