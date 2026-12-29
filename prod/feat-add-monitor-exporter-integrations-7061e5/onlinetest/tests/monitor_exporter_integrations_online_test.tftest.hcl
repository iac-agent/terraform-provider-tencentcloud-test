# Online tests for the tencentcloud_monitor_exporter_integrations data source
# (DescribeExporterIntegrations, monitor v20180724).
#
# No override_data / mock values are used: every run block queries the real
# cloud API and asserts values returned by the real DescribeExporterIntegrations
# response (cross-validated against the exporter integration the test itself
# creates, or the one supplied in 「01 执行前置」). The test is fully destroyed
# by `terraform test` at the end of the run.

# ---------------------------------------------------------------------------
# 1. Minimal configuration: only the Required instance_id, no Optional filter.
#    The cloud returns every integration of the instance, so the integration
#    created/supplied for this test must show up in the list.
# ---------------------------------------------------------------------------
run "query_minimal_unfiltered" {
  command = apply

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.id != null && data.tencentcloud_monitor_exporter_integrations.minimal.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_monitor_exporter_integrations.minimal.id}"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.instance_id == local.tmp_instance_id
    error_message = "instance_id should keep the configured value ${local.tmp_instance_id}, got: ${data.tencentcloud_monitor_exporter_integrations.minimal.instance_id}"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.integration_set != null
    error_message = "integration_set should resolve to a (possibly empty) list from the real cloud response"
  }

  assert {
    condition     = contains(output.integration_names, local.integration_name)
    error_message = "the unfiltered query should contain the integration ${local.integration_name} created/supplied for this test, got: ${jsonencode(output.integration_names)}"
  }

  # If a real TMP instance whose own integrations are unknown was supplied via
  # the dependency form, the positive-match runs are skipped: the integration
  # the test would create on it is not managed here.
  assert {
    condition     = var.instance_id == "" || local.integration_name != ""
    error_message = "when instance_id is supplied via the dependency form, integration_name must also be supplied (name of an existing exporter integration of that instance) so the positive-match assertions have a real target"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.minimal.integration_set :
      item.name != null && item.name != "" && item.kind != null && item.kind != ""
    ])
    error_message = "every integration returned by the unfiltered query should carry a non-empty name and kind"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.minimal.integration_set :
      item.status != null
    ])
    error_message = "every integration returned should carry a non-null numeric status"
  }
}

# ---------------------------------------------------------------------------
# 2. Optional filters kind + name: the returned list must contain the target
#    integration and every returned item must match the kind filter.
# ---------------------------------------------------------------------------
run "query_filtered_by_kind_and_name" {
  command = apply

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.filtered.id != null && data.tencentcloud_monitor_exporter_integrations.filtered.id != ""
    error_message = "filtered data source id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.filtered.instance_id == local.tmp_instance_id && data.tencentcloud_monitor_exporter_integrations.filtered.kind == var.integration_kind && data.tencentcloud_monitor_exporter_integrations.filtered.name == local.integration_name
    error_message = "configured instance_id / kind / name filters should be preserved in state"
  }

  assert {
    condition     = contains(output.filtered_names, local.integration_name)
    error_message = "the kind+name filtered query should return the integration ${local.integration_name}, got: ${jsonencode(output.filtered_names)}"
  }

  assert {
    condition     = output.filtered_count >= 1 && output.filtered_count <= output.integration_count
    error_message = "the filtered result should be a non-empty subset of the unfiltered result, got filtered=${output.filtered_count} unfiltered=${output.integration_count}"
  }

  assert {
    condition = alltrue([
      for k in output.filtered_kinds : k == var.integration_kind
    ])
    error_message = "every item returned by the kind filter query should have kind == ${var.integration_kind}, got: ${jsonencode(output.filtered_kinds)}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.filtered.integration_set :
      item.name != null && item.kind != null
    ])
    error_message = "every filtered item should expose name and kind"
  }
}

# ---------------------------------------------------------------------------
# 3. Optional filter kind only (driven through the variable-bound query).
# ---------------------------------------------------------------------------
run "query_by_kind_filter" {
  command = apply

  variables {
    query_kind = var.integration_kind
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.id != null && data.tencentcloud_monitor_exporter_integrations.by_filters.id != ""
    error_message = "by_filters data source id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.kind == var.integration_kind
    error_message = "the kind filter should be kept in state as configured, got: ${data.tencentcloud_monitor_exporter_integrations.by_filters.kind}"
  }

  assert {
    condition     = contains(output.by_filters_names, local.integration_name)
    error_message = "the kind filter query should return the integration ${local.integration_name}, got: ${jsonencode(output.by_filters_names)}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set :
      item.kind == var.integration_kind
    ])
    error_message = "every item returned by the kind filter query should have the configured kind"
  }
}

# ---------------------------------------------------------------------------
# 4. Optional filter name only.
# ---------------------------------------------------------------------------
run "query_by_name_filter" {
  command = apply

  variables {
    query_name = local.integration_name
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.id != null && data.tencentcloud_monitor_exporter_integrations.by_filters.id != ""
    error_message = "by_filters data source id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.name == local.integration_name
    error_message = "the name filter should be kept in state as configured, got: ${data.tencentcloud_monitor_exporter_integrations.by_filters.name}"
  }

  assert {
    condition     = contains(output.by_filters_names, local.integration_name)
    error_message = "the name filter query should return the integration ${local.integration_name}, got: ${jsonencode(output.by_filters_names)}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set :
      item.name != null && item.name != ""
    ])
    error_message = "every item returned by the name filter query should expose a non-empty name"
  }
}

# ---------------------------------------------------------------------------
# 5. Optional filter kube_type only (cluster-type integrations only; the plain
#    integration created by this test is not cluster-bound, so the result must
#    never exceed the unfiltered result).
# ---------------------------------------------------------------------------
run "query_by_kube_type_filter" {
  command = apply

  variables {
    query_kube_type = 1
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.id != null && data.tencentcloud_monitor_exporter_integrations.by_filters.id != ""
    error_message = "by_filters data source id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.kube_type == 1
    error_message = "kube_type filter should be kept in state as configured (1 = TKE), got: ${data.tencentcloud_monitor_exporter_integrations.by_filters.kube_type}"
  }

  assert {
    condition     = output.by_filters_count <= output.integration_count
    error_message = "the kube_type-filtered result should never exceed the unfiltered result, got filtered=${output.by_filters_count} unfiltered=${output.integration_count}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set :
      item.name != null
    ])
    error_message = "every item returned by the kube_type filter query should be well-formed"
  }
}

# ---------------------------------------------------------------------------
# 5b. Optional filter cluster_id only.
# ---------------------------------------------------------------------------
run "query_by_cluster_id_filter" {
  command = apply

  variables {
    query_cluster_id = "cls-ai-online-7061e5"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.id != null && data.tencentcloud_monitor_exporter_integrations.by_filters.id != ""
    error_message = "by_filters data source id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.cluster_id == "cls-ai-online-7061e5"
    error_message = "cluster_id filter should be kept in state as configured"
  }

  assert {
    condition     = output.by_filters_count <= output.integration_count
    error_message = "the cluster_id-filtered result should never exceed the unfiltered result, got filtered=${output.by_filters_count} unfiltered=${output.integration_count}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set :
      item.name != null
    ])
    error_message = "every item returned by the cluster_id filter query should be well-formed"
  }
}

# ---------------------------------------------------------------------------
# 6. Non-matching name filter must really be applied by the cloud API (returns
#    an empty list instead of the whole unfiltered set).
# ---------------------------------------------------------------------------
run "query_non_matching_name_returns_empty" {
  command = apply

  variables {
    query_name = "ai-online-7061e5-not-exist"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.id != null && data.tencentcloud_monitor_exporter_integrations.by_filters.id != ""
    error_message = "by_filters data source id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.name == "ai-online-7061e5-not-exist"
    error_message = "the non-matching name filter should be kept in state as configured"
  }

  assert {
    condition     = output.by_filters_count == 0
    error_message = "the name filter ai-online-7061e5-not-exist should match nothing, got: ${jsonencode(output.by_filters_names)}"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set != null && length(data.tencentcloud_monitor_exporter_integrations.by_filters.integration_set) == 0
    error_message = "no-match query should return an empty integration_set list, not a failure"
  }
}

# ---------------------------------------------------------------------------
# 7. Repeated read is stable: the same unfiltered query returns the same set
#    of integration names (only the random token id changes per read).
# ---------------------------------------------------------------------------
run "query_repeat_unfiltered_stable" {
  command = apply

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.id != null && data.tencentcloud_monitor_exporter_integrations.minimal.id != ""
    error_message = "repeated read should still return a non-empty random token id"
  }

  assert {
    condition     = data.tencentcloud_monitor_exporter_integrations.minimal.instance_id == local.tmp_instance_id
    error_message = "repeated read should keep instance_id as configured"
  }

  assert {
    condition     = join(",", sort(output.integration_names)) == join(",", sort(run.query_minimal_unfiltered.integration_names))
    error_message = "the unfiltered integration name set should be stable across repeated reads, got: ${jsonencode(sort(output.integration_names))} vs ${jsonencode(sort(run.query_minimal_unfiltered.integration_names))}"
  }

  assert {
    condition     = output.integration_count == run.query_minimal_unfiltered.integration_count
    error_message = "the unfiltered integration count should be stable across repeated reads, got ${output.integration_count} vs ${run.query_minimal_unfiltered.integration_count}"
  }
}
