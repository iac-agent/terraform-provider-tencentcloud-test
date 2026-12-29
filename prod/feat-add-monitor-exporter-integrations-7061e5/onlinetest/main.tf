provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for the tencentcloud_monitor_exporter_integrations data source
# (DescribeExporterIntegrations, monitor v20180724).
#
# Schema authority (assess conclusion + provider implementation):
#   Required inputs : instance_id (string)
#   Optional inputs : kube_type (int: 1 = TKE / 2 = EKS / 3 = MEKS),
#                     cluster_id (string), kind (string), name (string)
#   Computed outputs: id (string, random token from fwHelper.BuildToken()),
#                     integration_set (list of object with name / kind /
#                     content / status(int) / category / instance_desc /
#                     grafana_dashboard_url)
#
# DescribeExporterIntegrations is a pure read query: it changes nothing on the
# cloud side. The test creates (or accepts from the 「01 执行前置」 form):
#   * a dedicated intranet VPC + subnet (free),
#   * a postpaid Cloud Monitor Prometheus (TMP) instance (billed by usage,
#     shortest retention 15 days) — only when instance_id is left empty,
#   * one cvm-http-sd-exporter integration on that instance (free) — only
#     when integration_name is left empty.
# Everything the test creates is destroyed by `terraform test` at the end of
# the run, so no residue is left behind. No existing resource is referenced or
# modified.
# ==============================================================================

locals {
  # Fixed unique suffix (last 6 chars of the task id) so the objects created by
  # this test can never collide with existing resources in the account.
  name_prefix = "ai-online-7061e5"

  # Dependency ids: a value filled in the 「01 执行前置」 form wins, otherwise the
  # dedicated resources self-created below are used. The VPC / subnet are only
  # created when the test also self-creates the TMP instance (a supplied
  # instance_id already lives in its own network).
  self_instance    = var.instance_id == "" ? 1 : 0
  self_integration = var.instance_id == "" && var.integration_name == "" ? 1 : 0
  create_vpc       = var.instance_id == "" && var.vpc_id == "" ? 1 : 0
  create_subnet    = var.instance_id == "" && var.subnet_id == "" ? 1 : 0
  instance_name    = "${var.instance_name}-tfagentflow"
  vpc_id           = var.vpc_id != "" ? var.vpc_id : try(tencentcloud_vpc.this[0].id, "")
  subnet_id        = var.subnet_id != "" ? var.subnet_id : try(tencentcloud_subnet.this[0].id, "")
  tmp_instance_id  = var.instance_id != "" ? var.instance_id : tencentcloud_monitor_tmp_instance.this[0].id
  # The integration resource id is `<name>#<instance_id>#<kind>`; the `name`
  # filter of DescribeExporterIntegrations matches the integration name only.
  integration_name = var.integration_name != "" ? var.integration_name : try(split("#", tencentcloud_monitor_tmp_exporter_integration_v2.this[0].id)[0], "")
}

# ---------------------------------------------------------------------------
# Dependency resources (self-created only when the matching variable is empty)
# ---------------------------------------------------------------------------

resource "tencentcloud_vpc" "this" {
  count = local.create_vpc

  name       = "${local.name_prefix}-vpc"
  cidr_block = "10.99.0.0/16"

  tags = {
    createdBy = "tf-agentflow"
  }
}

resource "tencentcloud_subnet" "this" {
  count = local.create_subnet

  availability_zone = var.zone
  vpc_id            = local.vpc_id
  name              = "${local.name_prefix}-subnet"
  cidr_block        = "10.99.1.0/24"

  tags = {
    createdBy = "tf-agentflow"
  }
}

# Cheapest Cloud Monitor Prometheus (TMP) instance: postpaid by usage, shortest
# retention (15 days), private intranet only, no Grafana / public exposure.
resource "tencentcloud_monitor_tmp_instance" "this" {
  count = local.self_instance

  instance_name       = local.instance_name
  vpc_id              = local.vpc_id
  subnet_id           = local.subnet_id
  data_retention_time = var.data_retention_time
  zone                = var.zone

  tags = {
    createdBy = "tf-agentflow"
  }
}

# One minimal exporter integration on the self-created instance so the
# positive-match runs have a real cloud record to find (free of charge,
# destroyed at the end). Never created on an existing instance supplied via
# the dependency form.
resource "tencentcloud_monitor_tmp_exporter_integration_v2" "this" {
  count = local.self_integration

  instance_id = local.tmp_instance_id
  kind        = var.integration_kind
  content     = var.integration_content
}

# ---------------------------------------------------------------------------
# Data source under test
# ---------------------------------------------------------------------------

# Minimal configuration: only the Required instance_id (all Optional filters
# omitted => the cloud returns every integration of the instance).
data "tencentcloud_monitor_exporter_integrations" "minimal" {
  instance_id = local.tmp_instance_id
}

# Full configuration: every Optional filter set to a real value of the
# integration created above.
data "tencentcloud_monitor_exporter_integrations" "filtered" {
  instance_id = local.tmp_instance_id
  kind        = var.integration_kind
  name        = local.integration_name
}

# Filtered by the query variables (null => the filter is not sent by the
# provider: only non-null values are forwarded to the API). Driven per run
# block so the optional filters can be exercised independently.
data "tencentcloud_monitor_exporter_integrations" "by_filters" {
  instance_id = local.tmp_instance_id
  kube_type   = var.query_kube_type
  cluster_id  = var.query_cluster_id
  kind        = var.query_kind
  name        = var.query_name
}

output "data_source_id" {
  description = "Provider-minted random token id of the data source state."
  value       = data.tencentcloud_monitor_exporter_integrations.minimal.id
}

output "instance_id" {
  description = "Instance id echoed back by the data source."
  value       = data.tencentcloud_monitor_exporter_integrations.minimal.instance_id
}

output "integration_count" {
  description = "Number of exporter integrations returned by DescribeExporterIntegrations."
  value       = length(data.tencentcloud_monitor_exporter_integrations.minimal.integration_set)
}

output "integration_names" {
  description = "Names returned by the unfiltered query."
  value       = data.tencentcloud_monitor_exporter_integrations.minimal.integration_set[*].name
}

output "integration_kinds" {
  description = "Kinds returned by the unfiltered query."
  value       = data.tencentcloud_monitor_exporter_integrations.minimal.integration_set[*].kind
}

output "filtered_count" {
  description = "Number of integrations returned by the kind+name filtered query."
  value       = length(data.tencentcloud_monitor_exporter_integrations.filtered.integration_set)
}

output "filtered_names" {
  description = "Names returned by the kind+name filtered query."
  value       = data.tencentcloud_monitor_exporter_integrations.filtered.integration_set[*].name
}

output "filtered_kinds" {
  description = "Kinds returned by the kind+name filtered query."
  value       = data.tencentcloud_monitor_exporter_integrations.filtered.integration_set[*].kind
}

output "by_filters_count" {
  description = "Number of integrations returned by the variable-driven filtered query."
  value       = length(data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set)
}

output "by_filters_names" {
  description = "Names returned by the variable-driven filtered query."
  value       = data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set[*].name
}

output "by_filters_kind_filter" {
  description = "Configured kind filter of the variable-driven query (null when not sent)."
  value       = data.tencentcloud_monitor_exporter_integrations.by_filters.kind
}

output "by_filters_name_filter" {
  description = "Configured name filter of the variable-driven query (null when not sent)."
  value       = data.tencentcloud_monitor_exporter_integrations.by_filters.name
}
