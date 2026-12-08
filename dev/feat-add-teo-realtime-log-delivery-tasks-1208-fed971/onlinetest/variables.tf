variable "region" {
  description = "Tencent Cloud region used by the provider block, e.g. ap-guangzhou. TEO is a global service, the region only selects the API endpoint."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time, never committed)."
  type        = string
  sensitive   = true
}

variable "zone_id" {
  description = "ID of an existing EdgeOne site owned by the execution credentials (format zone-xxxxxxxxxxxx). It is the Required zone_id argument of tencentcloud_teo_realtime_log_delivery_tasks_1208 and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^zone-[a-z0-9]+$", var.zone_id))
    error_message = "zone_id must look like zone-xxxxxxxxxxxx."
  }
}

variable "task_entity" {
  description = "Entity (layer-7 domain or layer-4 proxy instance) that already has realtime log delivery tasks in that site, e.g. domain.example.com or sid-2s69eb5wcms7. It is used as the entity-list filter value of the data source and is only queried, never modified."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9]([A-Za-z0-9._-]*[A-Za-z0-9])?$", var.task_entity))
    error_message = "task_entity must be a domain name (domain.example.com) or a layer-4 proxy instance (sid-2s69eb5wcms7)."
  }
}

variable "task_type" {
  description = "Optional realtime log delivery task type used as the task-type filter value: cls, custom_endpoint, s3, aws_s3 or log_analysis. Leave it empty to skip the type filter (the query then returns every task type of the entity)."
  type        = string
  default     = null

  validation {
    condition = var.task_type == null ? true : contains(
      ["cls", "custom_endpoint", "s3", "aws_s3", "log_analysis"],
      var.task_type,
    )
    error_message = "task_type must be one of cls, custom_endpoint, s3, aws_s3 or log_analysis (or left empty / null)."
  }
}
