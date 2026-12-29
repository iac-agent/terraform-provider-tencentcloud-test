# Online test of the tencentcloud_monitor_exporter_integrations data source
# (DescribeExporterIntegrations, monitor v20180724).
#
# Only the credentials and the dependency resource ids (vpc_id / subnet_id /
# instance_id / integration_name) are injected at execution time; every other
# variable carries a usable default so the module plans with no manual input.
# No parameter value or secret is committed to this repository.

variable "region" {
  description = "Tencent Cloud region where the Prometheus (TMP) instance lives, e.g. ap-guangzhou."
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
# Dependency resource ids / names (page 「01 执行前置」, injected as __dep__<key>).
# Empty => the test self-creates the resource; filled => the given value is
# used and nothing is created for it.
# ---------------------------------------------------------------------------

variable "vpc_id" {
  description = "ID of the VPC hosting the Prometheus (TMP) instance (vpc-xxxxxxxx). Leave empty to let the test self-create a dedicated VPC (free of charge)."
  type        = string
  default     = ""
}

variable "subnet_id" {
  description = "ID of the subnet (in vpc_id) used by the Prometheus (TMP) instance (subnet-xxxxxxxx). Leave empty to let the test self-create a dedicated subnet (free of charge)."
  type        = string
  default     = ""
}

variable "instance_id" {
  description = "ID of an existing Cloud Monitor Prometheus (TMP) instance (prom-xxxxxxxx) whose exporter integrations are queried (DescribeExporterIntegrations InstanceId is Required). Leave empty to let the test self-create a dedicated postpaid TMP instance (billed by usage, shortest retention 15 days), which is destroyed at the end of the run."
  type        = string
  default     = ""
}

variable "integration_name" {
  description = "Name of an existing exporter integration of instance_id (used as the Name filter for the positive-match run). Leave empty to let the test self-create one cvm-http-sd-exporter integration on the self-created TMP instance; it is destroyed at the end of the run."
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# Business parameters (usable defaults, no manual input channel).
# ---------------------------------------------------------------------------

variable "zone" {
  description = "Availability zone of the self-created subnet / TMP instance (e.g. ap-guangzhou-4). Only used when the dependency ids are left empty."
  type        = string
  default     = "ap-guangzhou-4"
}

variable "instance_name" {
  description = "Name of the self-created TMP instance (unique suffix from the task id so it can never collide with an existing instance)."
  type        = string
  default     = "ai-online-7061e5-tmp"

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,50}$", var.instance_name))
    error_message = "instance_name must be 1-51 characters long and may only contain letters, digits and hyphens."
  }
}

variable "data_retention_time" {
  description = "Data retention time (in days) of the self-created TMP instance. 15 is the smallest legal value (cheapest form)."
  type        = number
  default     = 15

  validation {
    condition     = contains([15, 30, 45, 90, 180, 365, 730], var.data_retention_time)
    error_message = "data_retention_time must be one of 15, 30, 45, 90, 180, 365, 730."
  }
}

variable "integration_kind" {
  description = "Exporter integration kind created by the test and used as the Kind filter (a valid DescribePrometheusIntegrations ExporterType value)."
  type        = string
  default     = "cvm-http-sd-exporter"
}

variable "integration_content" {
  description = "Minimal valid integration config JSON of the self-created cvm-http-sd-exporter integration (a CVM scrape job in the test region)."
  type        = string
  default     = "{\"kind\":\"cvm-http-sd-exporter\",\"spec\":{\"job\":\"job_name: ai-online-7061e5-job\\nmetrics_path: /metrics\\ncvm_sd_configs:\\n- region: ap-guangzhou\\n  ports:\\n  - 9100\\n  filters:\\n  - name: tag:createdBy\\n    values:\\n    - tf-agentflow\"}}"
}

# ---------------------------------------------------------------------------
# Query business parameters driven per run block (null => filter not sent).
# ---------------------------------------------------------------------------

variable "query_kube_type" {
  description = "kube_type filter passed to the data source: 1 = TKE, 2 = EKS, 3 = MEKS. null means the filter is not sent."
  type        = number
  default     = null
}

variable "query_cluster_id" {
  description = "cluster_id filter passed to the data source. null means the filter is not sent."
  type        = string
  default     = null
}

variable "query_kind" {
  description = "kind filter passed to the data source. null means the filter is not sent."
  type        = string
  default     = null
}

variable "query_name" {
  description = "name filter passed to the data source. null means the filter is not sent."
  type        = string
  default     = null
}
