variable "region" {
  description = "Tencent Cloud region (DataBuddy must be available in that region)."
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

variable "workspace_id" {
  description = "DataBuddy workspace id the catalog is created in (e.g. 17973170604763378). Obtain it from the current DataBuddy workspace context."
  type        = string
}

variable "name_prefix" {
  description = "Prefix of the catalog name; the final name is `<prefix>-tfagentflow`. Catalog names are unique within the same workspace, so change the prefix when it is already taken."
  type        = string
}

variable "catalog_type" {
  description = "Catalog type. Valid values: TABLE, MODEL, VOLUME. It is ForceNew on the cloud side, so pick the value that matches the target workspace."
  type        = string
  default     = "TABLE"
}

variable "comment" {
  description = "Description of the catalog. Overridden by the second run of the online test to exercise UpdateCatalog."
  type        = string
  default     = "tf-agentflow online test catalog"
}
