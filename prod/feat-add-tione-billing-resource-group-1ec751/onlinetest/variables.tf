variable "region" {
  description = "Tencent Cloud region of the dependency TI-ONE billing resource group (TI-ONE v2021-11-11 must be available there). Safe default: ap-guangzhou; change it only together with resource_group_id."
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

# --- dependency id (filled in the "01 执行前置" form, injected as TF_VAR_resource_group_id) ---

variable "resource_group_id" {
  description = "ID of an existing TI-ONE billing resource group owned by the execution credentials (the ResourceGroupId from the CreateBillingResourceGroup response). It is the Required resource_group_id argument of the tencentcloud_tione_billing_resource_group data source and is only queried, never modified or deleted. This provider build manages no billing-resource-group resource (the group nodes are billed CVM resources), so the group cannot be self-created by the test and must be filled in the dependency form."
  type        = string
  default     = ""

  validation {
    condition     = var.resource_group_id == "" || length(trimspace(var.resource_group_id)) > 0
    error_message = "resource_group_id must be a non-empty resource group ID when provided."
  }
}

# --- auto-generated test values (no manual input channel; defaults must be usable) ---

variable "status_filter" {
  description = "Fallback value of the `InstanceStatus` filter used when the resource group has no node to sample a real status from; one of DEPLOYING/RUNNING/DEPLOY_FAILED/RELEASING/RELEASED/EXCEPTION/DEBT_OR_EXPIRED. An empty filtered result is acceptable."
  type        = string
  default     = "RUNNING"
}

variable "nonexist_instance_id" {
  description = "Placeholder node id used by the exact-match filter when the resource group has no node to sample from (syntactically valid but non-existent, so the filtered result is an empty list)."
  type        = string
  default     = "instance-ai-online-pUhtR4-nonexist"
}

variable "order" {
  description = "Sort order of the sorted query: ASC or DESC. Defaults to ASC."
  type        = string
  default     = "ASC"

  validation {
    condition     = contains(["ASC", "DESC"], var.order)
    error_message = "order must be ASC or DESC."
  }
}

variable "order_field" {
  description = "Sort field of the sorted query: CreateTime or ExpireTime. Defaults to CreateTime."
  type        = string
  default     = "CreateTime"

  validation {
    condition     = contains(["CreateTime", "ExpireTime"], var.order_field)
    error_message = "order_field must be CreateTime or ExpireTime."
  }
}
