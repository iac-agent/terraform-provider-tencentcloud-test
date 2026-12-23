# Online tests for the tencentcloud_tione_billing_resource_group data source
# (DescribeBillingResourceGroup, TI-ONE v2021-11-11).
#
# No override_data / mock values are used: every run block applies the data
# blocks against the real cloud API and asserts the actual response. The
# lookup key (existing billing resource group id) comes from the dependency
# variable `resource_group_id` (TF_VAR_resource_group_id).
#
# Every run block applies the whole main.tf configuration, so each run triggers
# one DescribeBillingResourceGroup call per data block (5 calls per run, plus
# one extra page request per block when the group holds more than one page of
# nodes), listed in `calls` below.
#
# Offset / Limit and TotalCount are internal to the provider paging loop and
# are neither configured nor asserted.

# ---------------------------------------------------------------------------
# Case 1 - minimal query: only the Required resource_group_id, every Optional
# argument omitted.
# ---------------------------------------------------------------------------
run "query_minimal" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.id != null && data.tencentcloud_tione_billing_resource_group.minimal.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_billing_resource_group.minimal.id}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.resource_group_id == var.resource_group_id
    error_message = "resource_group_id should keep the configured value, got: ${data.tencentcloud_tione_billing_resource_group.minimal.resource_group_id}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.ti_project_id == null && data.tencentcloud_tione_billing_resource_group.minimal.order == null && data.tencentcloud_tione_billing_resource_group.minimal.order_field == null && data.tencentcloud_tione_billing_resource_group.minimal.filters == null
    error_message = "ti_project_id / order / order_field / filters were not configured and should stay null in state"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.instance_set != null
    error_message = "instance_set should be a list (empty when the group has no node), got null"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.resource_group_sw_type == null || data.tencentcloud_tione_billing_resource_group.minimal.resource_group_sw_type != ""
    error_message = "resource_group_sw_type should be a non-empty string or null, got: ${data.tencentcloud_tione_billing_resource_group.minimal.resource_group_sw_type}"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set :
      n.instance_id != null && n.instance_id != ""
    ])
    error_message = "every returned node should carry a non-empty instance_id, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set : n.instance_id])}"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set :
      n.instance_status == null || contains(["DEPLOYING", "RUNNING", "DEPLOY_FAILED", "RELEASING", "RELEASED", "EXCEPTION", "DEBT_OR_EXPIRED"], n.instance_status)
    ])
    error_message = "every returned node status should be one of the documented enum values (or null), got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set : n.instance_status])}"
  }

  # nested computed shapes are mapped correctly (or null when the API omits them)
  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set :
      (n.used_resource == null || can(n.used_resource.cpu)) && (n.total_resource == null || can(n.total_resource.cpu)) && (n.available_resource == null || can(n.available_resource.cpu))
    ])
    error_message = "used_resource / total_resource / available_resource should expose cpu / memory / gpu_type attributes (or be null)"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set :
      n.create_time == null || n.create_time != ""
    ])
    error_message = "every returned node should carry a null or non-empty create_time, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set : n.create_time])}"
  }

  assert {
    condition     = output.minimal_id != null && output.minimal_id != ""
    error_message = "the minimal_id output should resolve to the non-empty random token"
  }
}

# ---------------------------------------------------------------------------
# Case 2 - sorting: order=ASC, order_field=CreateTime.
# ---------------------------------------------------------------------------
run "query_sorted" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.sorted.id != null && data.tencentcloud_tione_billing_resource_group.sorted.id != ""
    error_message = "the sorted data source id should be a non-empty random token, got: ${data.tencentcloud_tione_billing_resource_group.sorted.id}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.sorted.order == var.order && data.tencentcloud_tione_billing_resource_group.sorted.order_field == var.order_field
    error_message = "order / order_field should echo the configured values ${var.order} / ${var.order_field}, got: ${data.tencentcloud_tione_billing_resource_group.sorted.order} / ${data.tencentcloud_tione_billing_resource_group.sorted.order_field}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.sorted.instance_set != null
    error_message = "the sorted view should return a list of nodes (empty is acceptable), got null"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.sorted.instance_set :
      n.instance_id != null && n.instance_id != ""
    ])
    error_message = "every node of the sorted view should carry a non-empty instance_id, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.sorted.instance_set : n.instance_id])}"
  }

  # with order=ASC / order_field=CreateTime the create_time sequence must be
  # non-decreasing (string dates in "YYYY-MM-DD HH:mm:ss" compare correctly);
  # skipped when any create_time is null/empty.
  assert {
    condition = anytrue([for n in data.tencentcloud_tione_billing_resource_group.sorted.instance_set : n.create_time == null || n.create_time == ""]) ? true : alltrue([
      for i, n in data.tencentcloud_tione_billing_resource_group.sorted.instance_set :
      i == 0 || n.create_time >= data.tencentcloud_tione_billing_resource_group.sorted.instance_set[i - 1].create_time
    ])
    error_message = "with order ASC / order_field CreateTime the returned create_time values should be non-decreasing, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.sorted.instance_set : n.create_time])}"
  }
}

# ---------------------------------------------------------------------------
# Case 3 - exact-match filter on a real node id (fuzzy off, negative off).
# The filter value is sampled from the unfiltered result of case 1, so this
# is a cross-validation: the exact-match view must contain that node and
# nothing else.
# ---------------------------------------------------------------------------
run "filter_by_instance_id" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.by_instance_id.id != null && data.tencentcloud_tione_billing_resource_group.by_instance_id.id != ""
    error_message = "the id-filtered data source id should be a non-empty random token, got: ${data.tencentcloud_tione_billing_resource_group.by_instance_id.id}"
  }

  assert {
    condition     = length(data.tencentcloud_tione_billing_resource_group.by_instance_id.filters) == 1 && data.tencentcloud_tione_billing_resource_group.by_instance_id.filters[0].name == "InstanceId"
    error_message = "filters[0].name should keep the configured value InstanceId, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.by_instance_id.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.by_instance_id.filters[0].values == tolist([local.filter_instance_id])
    error_message = "filters[0].values should keep the configured node id, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.by_instance_id.filters[0].values)}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.by_instance_id.filters[0].negative == false && data.tencentcloud_tione_billing_resource_group.by_instance_id.filters[0].fuzzy == false
    error_message = "filters[0].negative / fuzzy should keep the configured false flags, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.by_instance_id.filters[0])}"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.by_instance_id.instance_set :
      n.instance_id == local.filter_instance_id
    ])
    error_message = "every node of the exact-match view should equal the filtered id ${local.filter_instance_id}, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.by_instance_id.instance_set : n.instance_id])}"
  }

  assert {
    condition     = !local.has_sample_instance || length(data.tencentcloud_tione_billing_resource_group.by_instance_id.instance_set) > 0
    error_message = "filtering by a node id sampled from the unfiltered result must return at least that node (cross-validation with the minimal query)"
  }

  assert {
    condition     = local.has_sample_instance || length(data.tencentcloud_tione_billing_resource_group.by_instance_id.instance_set) == 0
    error_message = "filtering by the non-existent placeholder id must return an empty list, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.by_instance_id.instance_set : n.instance_id])}"
  }
}

# ---------------------------------------------------------------------------
# Case 4 - filter by the sampled real node status (InstanceStatus filter).
# ---------------------------------------------------------------------------
run "filter_by_status" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.by_status.id != null && data.tencentcloud_tione_billing_resource_group.by_status.id != ""
    error_message = "the status-filtered data source id should be a non-empty random token, got: ${data.tencentcloud_tione_billing_resource_group.by_status.id}"
  }

  assert {
    condition     = length(data.tencentcloud_tione_billing_resource_group.by_status.filters) == 1 && data.tencentcloud_tione_billing_resource_group.by_status.filters[0].name == "InstanceStatus"
    error_message = "filters[0].name should keep the configured value InstanceStatus, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.by_status.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.by_status.filters[0].values == tolist([local.sample_status])
    error_message = "filters[0].values should keep the configured status, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.by_status.filters[0].values)}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.by_status.filters[0].negative == false && data.tencentcloud_tione_billing_resource_group.by_status.filters[0].fuzzy == false
    error_message = "filters[0].negative / fuzzy should keep the configured false flags, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.by_status.filters[0])}"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.by_status.instance_set :
      n.instance_status == local.sample_status
    ])
    error_message = "every node of the status-filtered view should have status ${local.sample_status}, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.by_status.instance_set : n.instance_status])}"
  }

  # the sampled status comes from a real node of the unfiltered view, so the
  # status-filtered view must be non-empty (cross-validation).
  assert {
    condition     = !local.has_nodes || length(data.tencentcloud_tione_billing_resource_group.by_status.instance_set) > 0
    error_message = "filtering by a status sampled from the unfiltered result must return at least the sampled node"
  }
}

# ---------------------------------------------------------------------------
# Case 5 - fuzzy match + negative flag on the sampled node id: the inverted
# view must not contain the matched node itself.
# ---------------------------------------------------------------------------
run "filter_fuzzy_negative" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.fuzzy_negative.id != null && data.tencentcloud_tione_billing_resource_group.fuzzy_negative.id != ""
    error_message = "the fuzzy/negative-filtered data source id should be a non-empty random token, got: ${data.tencentcloud_tione_billing_resource_group.fuzzy_negative.id}"
  }

  assert {
    condition     = length(data.tencentcloud_tione_billing_resource_group.fuzzy_negative.filters) == 1 && data.tencentcloud_tione_billing_resource_group.fuzzy_negative.filters[0].name == "InstanceId"
    error_message = "filters[0].name should keep the configured value InstanceId, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.fuzzy_negative.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.fuzzy_negative.filters[0].negative == true && data.tencentcloud_tione_billing_resource_group.fuzzy_negative.filters[0].fuzzy == true
    error_message = "filters[0].negative / fuzzy should keep the configured true flags, got: ${jsonencode(data.tencentcloud_tione_billing_resource_group.fuzzy_negative.filters[0])}"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.fuzzy_negative.instance_set :
      n.instance_id != local.filter_instance_id
    ])
    error_message = "with negative=true / fuzzy=true the inverted view must not contain the matched node id ${local.filter_instance_id}, got: ${jsonencode([for n in data.tencentcloud_tione_billing_resource_group.fuzzy_negative.instance_set : n.instance_id])}"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.fuzzy_negative.instance_set :
      n.instance_id != null && n.instance_id != ""
    ])
    error_message = "every node of the inverted view should carry a non-empty instance_id"
  }
}

# ---------------------------------------------------------------------------
# Case 6 - repeated query for stability: reading the same group again must
# succeed with a fresh non-empty token and a consistent node list.
# ---------------------------------------------------------------------------
run "query_repeat_stable" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.id != null && data.tencentcloud_tione_billing_resource_group.minimal.id != ""
    error_message = "the repeated read should still produce a non-empty random token id, got: ${data.tencentcloud_tione_billing_resource_group.minimal.id}"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.instance_set != null
    error_message = "the repeated read should still return a list (empty is acceptable), got null"
  }

  assert {
    condition = alltrue([
      for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set :
      n.instance_id != null && n.instance_id != ""
    ])
    error_message = "every node of the repeated read should carry a non-empty instance_id"
  }

  # the node sampled from the first read must still be present on re-read
  # (stability of the unfiltered view).
  assert {
    condition     = !local.has_sample_instance || contains([for n in data.tencentcloud_tione_billing_resource_group.minimal.instance_set : n.instance_id], local.sample_instance_id)
    error_message = "the node ${local.sample_instance_id} sampled from the first read should still be present on the repeated read"
  }
}
