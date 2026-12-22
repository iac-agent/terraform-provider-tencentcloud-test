variable "region" {
  description = "Tencent Cloud region where the CKafka instance and its routine maintenance task configuration are created (e.g. ap-guangzhou). Safe default: ap-guangzhou."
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
# Dependency resource ids. Each one is optional: when left empty (default) the
# test creates the dependency itself and destroys it at the end of the run.
# Supplying an existing id from the "01 execution prerequisites" dependency
# area replaces the self-created object so nothing extra is created.
# ---------------------------------------------------------------------------
variable "vpc_id" {
  description = "Optional id of an existing VPC (format vpc-xxxxxxxx) used as the network of the CKafka instance created by the test. Leave empty (default) to let the test create and destroy its own VPC. Must live in var.region."
  type        = string
  default     = null

  validation {
    condition     = var.vpc_id == null || trimspace(var.vpc_id) == "" || can(regex("^vpc-[a-z0-9]+$", var.vpc_id))
    error_message = "vpc_id must look like vpc-xxxxxxxx when provided, or be left empty."
  }
}

variable "subnet_id" {
  description = "Optional id of an existing subnet (format subnet-xxxxxxxx) used as the subnet of the CKafka instance created by the test. Leave empty (default) to let the test create and destroy its own subnet. Must belong to the VPC in var.vpc_id / the self-created VPC and live in var.region."
  type        = string
  default     = null

  validation {
    condition     = var.subnet_id == null || trimspace(var.subnet_id) == "" || can(regex("^subnet-[a-z0-9]+$", var.subnet_id))
    error_message = "subnet_id must look like subnet-xxxxxxxx when provided, or be left empty."
  }
}

variable "instance_id" {
  description = "Optional id of an existing CKafka instance (format ckafka-xxxxxxxx) that hosts the routine maintenance task configuration. Leave empty (default) to let the test create and destroy its own CKafka instance (postpaid, minimal valid spec). The task configuration written to the instance is not deleted with the resource, so do not point this at an instance whose routine maintenance task settings must be preserved."
  type        = string
  default     = null

  validation {
    condition     = var.instance_id == null || trimspace(var.instance_id) == "" || can(regex("^ckafka-[A-Za-z0-9]+$", var.instance_id))
    error_message = "instance_id must look like ckafka-xxxxxxxx when provided, or be left empty."
  }
}

# ---------------------------------------------------------------------------
# Dependency object parameters (only used when the dependency is self-created).
# ---------------------------------------------------------------------------
variable "instance_name" {
  description = "Name prefix of the CKafka instance created by the test. A fixed `-tfagentflow` suffix is appended so the name can never collide with an existing instance, e.g. `ai-online-9488a0`."
  type        = string
  default     = "ai-online-9488a0"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,60}$", var.instance_name))
    error_message = "instance_name must be 1-61 characters of letters, digits and hyphens."
  }
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC created by the test, e.g. `10.99.0.0/16`."
  type        = string
  default     = "10.99.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block of the subnet created by the test, must be inside var.vpc_cidr, e.g. `10.99.1.0/24`."
  type        = string
  default     = "10.99.1.0/24"
}

variable "kafka_version" {
  description = "Kafka version of the CKafka instance created by the test (e.g. 2.4.1)."
  type        = string
  default     = "2.4.1"
}

variable "band_width" {
  description = "Internal peak bandwidth (MB/s) of the CKafka instance created by the test."
  type        = number
  default     = 20
}

variable "disk_size" {
  description = "Disk size (GB) of the CKafka instance created by the test."
  type        = number
  default     = 500
}

variable "partition" {
  description = "Max partition count of the CKafka instance created by the test."
  type        = number
  default     = 400
}

# ---------------------------------------------------------------------------
# Business parameters of tencentcloud_ckafka_routine_maintenance_task_config.
# Every required / optional argument carries a ready-to-use valid default, so
# no user input is needed (the front-end renders no parameter input form).
# ---------------------------------------------------------------------------
variable "maintenance_type" {
  description = "Routine maintenance category: QUOTA, ANALYSIS, RE_BALANCE or ELASTIC_BANDWIDTH."
  type        = string
  default     = "QUOTA"

  validation {
    condition     = contains(["QUOTA", "ANALYSIS", "RE_BALANCE", "ELASTIC_BANDWIDTH"], var.maintenance_type)
    error_message = "maintenance_type must be one of QUOTA, ANALYSIS, RE_BALANCE or ELASTIC_BANDWIDTH."
  }
}

variable "maintenance_subtype" {
  description = "Routine maintenance sub category: INSTANCE_STORAGE_CAPACITY (automatic disk scale-out) or MESSAGE_RETENTION_PERIOD (dynamic message retention policy)."
  type        = string
  default     = "INSTANCE_STORAGE_CAPACITY"

  validation {
    condition     = contains(["INSTANCE_STORAGE_CAPACITY", "MESSAGE_RETENTION_PERIOD"], var.maintenance_subtype)
    error_message = "maintenance_subtype must be INSTANCE_STORAGE_CAPACITY or MESSAGE_RETENTION_PERIOD."
  }
}

variable "topic_name" {
  description = "Topic name of the routine maintenance task configuration."
  type        = string
  default     = "ai-online-9488a0-topic"
}

variable "configure_threshold" {
  description = "Task trigger threshold of the routine maintenance task configuration. The update run block raises it to exercise the in-place update path."
  type        = number
  default     = 80
}

variable "configure_step_size" {
  description = "Task adjustment step size of the routine maintenance task configuration."
  type        = number
  default     = 10
}

variable "configure_limit" {
  description = "Task adjustment upper limit of the routine maintenance task configuration. The update run block raises it to exercise the in-place update path."
  type        = number
  default     = 100
}

variable "planned_time" {
  description = "Expected trigger time of the task, stored as the offset in seconds from 0 AM of the current day (e.g. 3600 = 01:00)."
  type        = number
  default     = 3600
}

variable "extra_config" {
  description = "Additional task information (JSON string)."
  type        = string
  default     = "{}"
}

variable "status" {
  description = "Task status: 0 enabled, 1 disabled."
  type        = number
  default     = 0
}

variable "week" {
  description = "Day(s) of the week on which the task runs, e.g. `1,2,3,4,5`."
  type        = string
  default     = "1,2,3,4,5"
}
