variable "region" {
  description = "Tencent Cloud region where the CSIP custom risk rule query is issued."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "member_id" {
  description = "Optional member IDs of the organization account used to scope the query. Leave empty (default) to query with the current credentials."
  type        = list(string)
  default     = []
}
