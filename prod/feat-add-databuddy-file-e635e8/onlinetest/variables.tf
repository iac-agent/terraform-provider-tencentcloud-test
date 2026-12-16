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
  description = "DataBuddy workspace id the file is created in (e.g. wsp-gz1un0f0). Obtain it from the DataBuddy console / ListWorkspaces API."
  type        = string
}

variable "file_name_prefix" {
  description = "Prefix of the DataBuddy file name; the final name is `<prefix>-tfagentflow.py`. File names must be unique within the target folder, so change the prefix when it is already taken."
  type        = string
}

variable "parent_folder_path" {
  description = "Parent folder path of the file, starting with / and without a trailing / (e.g. /etl/daily); pass / for the root directory. Defaults to the workspace root directory."
  type        = string
  default     = "/"
}

variable "file_type" {
  description = "DataBuddy file type. Valid values: FILE (normal file/script), NOTEBOOK_FILE (Notebook), SQL_FILE (SQL file)."
  type        = string
  default     = "FILE"
}

variable "file_content" {
  description = "Initial content of the file (plain text). Overridden by the second run of the online test to exercise UpdateFile (UPDATE_CONTENT)."
  type        = string
  default     = "print('hello databuddy tfagentflow')\n"
}
