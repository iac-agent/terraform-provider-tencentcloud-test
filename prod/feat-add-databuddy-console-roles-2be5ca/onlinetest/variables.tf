variable "region" {
  description = "Tencent Cloud region for the online tests (e.g. ap-guangzhou)."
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

variable "role_keyword" {
  description = "Fuzzy keyword used to filter DataBuddy console roles by role name or description (e.g. a role name fragment such as \"Admin\" or the first character of an existing console role name in the executing account)."
  type        = string
}
