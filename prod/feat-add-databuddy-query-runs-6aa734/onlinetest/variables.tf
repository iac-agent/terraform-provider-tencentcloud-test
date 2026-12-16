variable "region" {
  description = "Tencent Cloud region used to call the DataBuddy (databuddy) v20260715 endpoints (e.g. ap-guangzhou)."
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
  description = "DataBuddy workspace ID that owns the SQL query whose run records are queried (required by ListQueryRuns). Example: 17697410068842890. Must exist in the account used at execution time."
  type        = string
}

variable "query_id" {
  description = "DataBuddy SQL query ID whose run records are queried (required by ListQueryRuns). Source: the QueryId returned by the CreateQuery / ListQueries API of the same workspace. Example: 831897538112569344."
  type        = string
}
