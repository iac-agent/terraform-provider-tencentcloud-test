# Mock tests for the tencentcloud_tione_billing_resource_group data source
# (DescribeBillingResourceGroup, TI-ONE v2021-11-11).
#
# Tencent Cloud API request fields Offset/Limit and response field
# TotalCount are handled by the internal paging loop and are not part of the
# data source schema, so they are not configured or asserted here.
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and fails with
# "expected object type, found tuple"), so the list-of-object attributes
# (filters, instance_set) are not put into the override values: the
# configured filters persist from the configuration, and instance_set stays
# an empty list. The nested instance_set element mapping is covered by Go
# unit tests in the provider repository.

override_data {
  target = data.tencentcloud_tione_billing_resource_group.minimal
  values = {
    id = "mock-tione-brg-minimal"
  }
}

override_data {
  target = data.tencentcloud_tione_billing_resource_group.filtered
  values = {
    id                    = "mock-tione-brg-filtered"
    resource_group_sw_type = "MANAGED"
  }
}

# Schema-level plan: Required resource_group_id plus omitted Optional
# arguments must be accepted by the schema and stay null during plan.
run "plan_minimal_query" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.resource_group_id == "rg-mock-0001"
    error_message = "resource_group_id should keep the configured value during plan"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.ti_project_id == null && data.tencentcloud_tione_billing_resource_group.minimal.order == null && data.tencentcloud_tione_billing_resource_group.minimal.order_field == null && data.tencentcloud_tione_billing_resource_group.minimal.filters == null
    error_message = "omitted Optional arguments should stay null during plan"
  }
}

# Schema-level plan: every exposed query input is accepted by the schema
# (workspace, sort options and the Filter nested object).
run "plan_filtered_query" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.filtered.resource_group_id == "rg-mock-0002" && data.tencentcloud_tione_billing_resource_group.filtered.ti_project_id == "0" && data.tencentcloud_tione_billing_resource_group.filtered.order == "ASC" && data.tencentcloud_tione_billing_resource_group.filtered.order_field == "ExpireTime"
    error_message = "resource_group_id / ti_project_id / order / order_field should keep configured values during plan"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.filtered.filters[0].name == "InstanceId" && data.tencentcloud_tione_billing_resource_group.filtered.filters[0].values == tolist(["instance-mock-0001", "instance-mock-0002"]) && data.tencentcloud_tione_billing_resource_group.filtered.filters[0].negative == false && data.tencentcloud_tione_billing_resource_group.filtered.filters[0].fuzzy == true
    error_message = "filters nested object attributes should be accepted by the schema"
  }
}

# Apply with override: minimal query is accepted and resolves to an empty
# instance_set list.
run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.minimal.id == "mock-tione-brg-minimal"
    error_message = "the data source id should be the mocked token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_billing_resource_group.minimal.instance_set) == 0
    error_message = "minimal query should resolve to an empty instance_set list"
  }
}

# Apply with override: configured query inputs survive into state, the
# computed resource_group_sw_type carries the mocked value, and the
# instance_set reference / output resolve end to end.
run "apply_filtered_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.filtered.id == "mock-tione-brg-filtered"
    error_message = "the filtered data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.filtered.resource_group_sw_type == "MANAGED" && data.tencentcloud_tione_billing_resource_group.filtered.resource_group_id == "rg-mock-0002" && data.tencentcloud_tione_billing_resource_group.filtered.ti_project_id == "0"
    error_message = "query arguments and the mocked resource_group_sw_type should persist in state"
  }

  assert {
    condition     = data.tencentcloud_tione_billing_resource_group.filtered.filters[0].name == "InstanceId" && data.tencentcloud_tione_billing_resource_group.filtered.filters[0].fuzzy == true
    error_message = "filters should persist in state"
  }

  assert {
    condition     = length(data.tencentcloud_tione_billing_resource_group.filtered.instance_set) == 0 && length(output.instance_ids) == 0
    error_message = "instance_set reference and its output should resolve to an empty list"
  }
}
