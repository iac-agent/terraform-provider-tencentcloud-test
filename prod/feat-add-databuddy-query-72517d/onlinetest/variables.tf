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
  description = "DataBuddy workspace id the SQL script is created in (e.g. wsp-gz1un0f0). It can be obtained from the current DataBuddy workspace context."
  type        = string
}

variable "query_name_prefix" {
  description = "Prefix of the SQL script name. The final name is `<prefix>-tfagentflow`; change the prefix when it is already taken in the workspace."
  type        = string
}

variable "parent_folder_id" {
  description = "Parent folder id of the SQL script. An empty string (default) means the root directory of the workspace; otherwise use a FileId returned by the ListFiles API."
  type        = string
  default     = ""
}

variable "sql_syntax" {
  description = "SQL syntax tag of the script: SPARK_SQL (default) or DORIS_SQL."
  type        = string
  default     = "SPARK_SQL"
}

variable "sql_content" {
  description = "Plain SQL text stored in the script (sent base64-encoded as storage.content). Overridden by the second run of the online test to exercise UpdateQuery."
  type        = string
  default     = "select 1"
}

variable "sql_content_updated" {
  description = "Plain SQL text used for the update run of the online test (sent base64-encoded as storage.content)."
  type        = string
  default     = "select 2"
}
