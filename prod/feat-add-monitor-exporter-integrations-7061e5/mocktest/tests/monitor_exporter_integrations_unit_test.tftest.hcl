# Mock tests for the tencentcloud_monitor_exporter_integrations data source
# (DescribeExporterIntegrations, monitor v20180724).
#
# Authoritative schema:
#   Required inputs : instance_id (string)
#   Optional inputs : kube_type (int), cluster_id (string), kind (string),
#                     name (string)
#   Computed outputs: id (random token), integration_set (list of object with
#                     name / kind / content / status(int) / category /
#                     instance_desc / grafana_dashboard_url)
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and fails with
# "expected object type, found tuple"; function calls such as tolist() are
# rejected in override values), so only the scalar attributes (id + the query
# inputs) are mocked and integration_set stays an empty list. The element
# mapping is covered by the provider's Go unit tests. All mocked values are
# self-invented placeholders and never bypass the assertions. The real
# checking power of these runs is the provider schema/plan validation:
# configuration accepted, Optional arguments omittable, attribute references
# and outputs resolvable.

override_data {
  target = data.tencentcloud_monitor_exporter_integrations.minimal
  values = {
    id          = "mock-exporter-integrations-token-0001"
    instance_id = "prom-mock0001"
  }
}

override_data {
  target = data.tencentcloud_monitor_exporter_integrations.filtered
  values = {
    id          = "mock-exporter-integrations-token-0002"
    instance_id = "prom-mock0002"
    kube_type   = 1
    cluster_id  = "cls-mock0002"
    kind        = "mysql-exporter"
    name        = "tf-mock-integration"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.instance_id == "prom-mock0001"
    error_message = "plan should accept the Required instance_id (all Optional arguments omitted) and keep it"
  }
}

run "plan_filtered_configuration" {
  command = plan

  assert {
    condition = data.tencentcloud_monitor_exporter_integrations.filtered.kube_type == 1 && data.tencentcloud_monitor_exporter_integrations.filtered.cluster_id == "cls-mock0002" && data.tencentcloud_monitor_exporter_integrations.filtered.kind == "mysql-exporter" && data.tencentcloud_monitor_exporter_integrations.filtered.name == "tf-mock-integration"
    error_message = "plan should accept and keep all Optional filter arguments (kube_type/cluster_id/kind/name)"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.id == "mock-exporter-integrations-token-0001"
    error_message = "data source id should resolve from the mocked token"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.instance_id == "prom-mock0001"
    error_message = "instance_id should keep its configured value in state"
  }

  assert {
    condition     = length(data.tencentcloud_monitor_exporter_integrations.minimal.integration_set) == 0
    error_message = "integration_set should be an empty list when the list-of-object is not mocked"
  }

  assert {
    condition     = output.minimal_id == "mock-exporter-integrations-token-0001" && output.minimal_instance_id == "prom-mock0001" && output.minimal_integration_count == 0
    error_message = "outputs should resolve from the data source attributes"
  }
}

run "apply_filtered_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.filtered.id == "mock-exporter-integrations-token-0002"
    error_message = "filtered data source id should resolve from the mocked token"
  }

  assert {
    condition     = output.filtered_filters == "prom-mock0002/1/cls-mock0002/mysql-exporter/tf-mock-integration"
    error_message = "configured filter arguments should keep their values and resolve through the output"
  }

  assert {
    condition     = length(output.filtered_integration_names) == 0
    error_message = "splat over integration_set[*].name should resolve against the schema (empty when not mocked)"
  }
}
