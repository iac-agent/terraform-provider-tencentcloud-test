# Online test of tencentcloud_cetcd_etcd_instance (cetcd v20220325).
#
# Only the credentials and the dependency resource ids (vpc_id /
# service_subnet_id / subnet_id) are injected at execution time; every other
# variable carries a usable default so the module plans with no manual input.
# No parameter value or secret is committed to this repository.

variable "region" {
  description = "Tencent Cloud region where the etcd instance (and the self-created VPC / subnets) live, e.g. ap-guangzhou. Must offer the Cloud Native Etcd service."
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

# ---------------------------------------------------------------------------
# Dependency resource ids (page 「01 执行前置」, injected as __dep__<key>).
# Empty => the test self-creates the resource; filled => the existing id is
# used and nothing is created for it.
# ---------------------------------------------------------------------------

variable "vpc_id" {
  description = "ID of the VPC the etcd instance belongs to (vpc-xxxxxxxx). Leave empty to let the test self-create a dedicated VPC (free of charge)."
  type        = string
  default     = ""
}

variable "service_subnet_id" {
  description = "ID of the subnet holding the ip addresses etcd exposes to clients (subnet-xxxxxxxx, must belong to vpc_id). Leave empty to let the test self-create a dedicated subnet (free of charge)."
  type        = string
  default     = ""
}

variable "subnet_id" {
  description = "ID of the subnet where the etcd node is deployed (subnet-xxxxxxxx, must belong to vpc_id). Leave empty to let the test self-create a dedicated subnet (free of charge)."
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# Business parameters of the etcd instance under test (usable defaults).
# ---------------------------------------------------------------------------

variable "zone" {
  description = "Availability zone of the self-created service subnet (e.g. ap-guangzhou-3). Only used when service_subnet_id is empty."
  type        = string
  default     = "ap-guangzhou-3"
}

variable "deploy_zone" {
  description = "Availability zone of the self-created etcd deploy subnet (e.g. ap-guangzhou-3). Only used when subnet_id is empty."
  type        = string
  default     = "ap-guangzhou-3"
}

variable "instance_name" {
  description = "Name of the etcd instance under test (the -tfagentflow suffix is appended by main.tf so it can never collide with an existing instance)."
  type        = string
  default     = "ai-online-aiqdmt-etcd"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,40}$", var.instance_name))
    error_message = "instance_name must be 1-41 characters long and may only contain letters, digits and hyphens."
  }
}

variable "instance_name_updated" {
  description = "New instance name applied by the update run through ModifyEtcdAttribute. Must differ from instance_name."
  type        = string
  default     = "ai-online-aiqdmt-etcd-renamed"
}

variable "etcd_version" {
  description = "etcd version to create (a valid DescribeEtcdAvailableVersions / cloud console version, e.g. 3.5.9)."
  type        = string
  default     = "3.5.9"
}

variable "size" {
  description = "Number of etcd nodes: 1, 3 or 5. Kept at 1, the cheapest form (single node, postpaid by hour)."
  type        = number
  default     = 1
}

variable "description" {
  description = "Description of the etcd cluster."
  type        = string
  default     = "created by agentflow online test"
}

variable "description_updated" {
  description = "New description applied by the update run through ModifyEtcdAttribute. Must differ from description."
  type        = string
  default     = "updated by agentflow online test"
}

variable "charge_type" {
  description = "Charge type of the etcd instance: POSTPAID_BY_HOUR (pay-as-you-go, cheapest for a short test) or PREPAID. Kept POSTPAID_BY_HOUR."
  type        = string
  default     = "POSTPAID_BY_HOUR"
}

variable "deletion_protection" {
  description = "Whether deletion protection is enabled on the etcd instance. Kept false so the instance can be destroyed at the end of the test; the update run exercises EnableEtcdInstanceDeletionProtection / DisableEtcdInstanceDeletionProtection by flipping it and flipping it back."
  type        = bool
  default     = false
}

variable "deletion_protection_updated" {
  description = "deletion_protection value set by the first update run (EnableEtcdInstanceDeletionProtection). The second update run sets it back to false (DisableEtcdInstanceDeletionProtection) so the instance stays destroyable."
  type        = bool
  default     = true
}

variable "tag_value" {
  description = "Value of the `createdBy` tag attached to the etcd instance."
  type        = string
  default     = "tf-agentflow"
}

variable "create_timeout" {
  description = "Maximum wait for the asynchronous CreateEtcdInstance task (DescribeEtcdTasks polling)."
  type        = string
  default     = "30m"
}
