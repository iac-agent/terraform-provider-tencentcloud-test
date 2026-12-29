provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# tencentcloud_monitor_exporter_integrations
# (DescribeExporterIntegrations, monitor v20180724) — read-only data source.
#
# Schema per the authoritative resource data:
#   instance_id      string  Required
#   kube_type        int     Optional   (1 = TKE, 2 = EKS, 3 = MEKS)
#   cluster_id       string  Optional
#   kind             string  Optional
#   name             string  Optional
#   id               string  Computed   (random token)
#   integration_set  list(object) Computed, element attributes:
#     name / kind / content / status(int) / category / instance_desc /
#     grafana_dashboard_url
# ==============================================================================

# Minimal configuration: only the Required argument set.
data "tencentcloud_monitor_exporter_integrations" "minimal" {
  instance_id = "prom-mock0001"
}

# Full configuration: every Optional filter argument set.
data "tencentcloud_monitor_exporter_integrations" "filtered" {
  instance_id = "prom-mock0002"
  kube_type   = 1
  cluster_id  = "cls-mock0002"
  kind        = "mysql-exporter"
  name        = "tf-mock-integration"
}

output "minimal_id" {
  value = data.tencentcloud_monitor_exporter_integrations.minimal.id
}

output "minimal_instance_id" {
  value = data.tencentcloud_monitor_exporter_integrations.minimal.instance_id
}

output "minimal_integration_count" {
  value = length(data.tencentcloud_monitor_exporter_integrations.minimal.integration_set)
}

output "filtered_id" {
  value = data.tencentcloud_monitor_exporter_integrations.filtered.id
}

output "filtered_filters" {
  value = "${data.tencentcloud_monitor_exporter_integrations.filtered.instance_id}/${data.tencentcloud_monitor_exporter_integrations.filtered.kube_type}/${data.tencentcloud_monitor_exporter_integrations.filtered.cluster_id}/${data.tencentcloud_monitor_exporter_integrations.filtered.kind}/${data.tencentcloud_monitor_exporter_integrations.filtered.name}"
}

output "filtered_integration_names" {
  value = data.tencentcloud_monitor_exporter_integrations.filtered.integration_set[*].name
}
