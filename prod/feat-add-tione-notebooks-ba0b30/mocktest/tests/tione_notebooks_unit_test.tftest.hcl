# Mock tests for the tencentcloud_tione_notebooks data source
# (DescribeNotebooks, TI-ONE v2021-11-11).
#
# Tencent Cloud API request/response fields Offset, Limit and TotalCount are
# handled internally by the paging loop and are not part of the data source
# schema, so they are not configured or asserted here.
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected object
# type, found tuple"), so the list-of-object attributes (filters, tag_filters,
# notebook_set) are not put into the override values: the configured query
# inputs persist from the configuration, and notebook_set stays an empty list.
# The nested notebook_set element mapping is covered by Go unit tests in the
# provider repository.

override_data {
  target = data.tencentcloud_tione_notebooks.minimal
  values = {
    id = "mock-tione-notebooks-minimal"
  }
}

override_data {
  target = data.tencentcloud_tione_notebooks.filtered
  values = {
    id            = "mock-tione-notebooks-filtered"
    ti_project_id = "0"
    order         = "DESC"
    order_field   = "UpdateTime"
  }
}

# Schema-level plan: empty block (all Optional arguments omitted) must pass.
run "plan_minimal_query" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_notebooks.minimal.ti_project_id == null && data.tencentcloud_tione_notebooks.minimal.order == null && data.tencentcloud_tione_notebooks.minimal.order_field == null
    error_message = "omitted Optional arguments should stay null during plan"
  }
}

# Schema-level plan: every exposed query input is accepted by the schema
# (filters with name/values/negative/fuzzy and tag_filters with tag_key/tag_values).
run "plan_filtered_query" {
  command = plan

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.ti_project_id == "0" && data.tencentcloud_tione_notebooks.filtered.order == "DESC" && data.tencentcloud_tione_notebooks.filtered.order_field == "UpdateTime"
    error_message = "ti_project_id / order / order_field should keep configured values during plan"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.filters[0].name == "Status" && data.tencentcloud_tione_notebooks.filtered.filters[0].values == tolist(["Running"]) && data.tencentcloud_tione_notebooks.filtered.filters[0].negative == false && data.tencentcloud_tione_notebooks.filtered.filters[0].fuzzy == true
    error_message = "filters nested object attributes should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.tag_filters[0].tag_key == "env" && data.tencentcloud_tione_notebooks.filtered.tag_filters[0].tag_values == tolist(["tf-test"])
    error_message = "tag_filters nested object attributes should be accepted by the schema"
  }
}

# Apply with override: empty query result is accepted and resolves to an empty
# notebook_set list.
run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_notebooks.minimal.id == "mock-tione-notebooks-minimal"
    error_message = "the data source id should be the mocked token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_notebooks.minimal.notebook_set) == 0
    error_message = "minimal query should resolve to an empty notebook_set list"
  }
}

# Apply with override: configured query inputs survive into state and the
# notebook_set list reference / outputs resolve end to end.
run "apply_filtered_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.id == "mock-tione-notebooks-filtered"
    error_message = "the filtered data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.ti_project_id == "0" && data.tencentcloud_tione_notebooks.filtered.order == "DESC" && data.tencentcloud_tione_notebooks.filtered.order_field == "UpdateTime"
    error_message = "query arguments should persist in state"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.filters[0].name == "Status" && data.tencentcloud_tione_notebooks.filtered.filters[0].fuzzy == true && data.tencentcloud_tione_notebooks.filtered.tag_filters[0].tag_key == "env"
    error_message = "filters and tag_filters should persist in state"
  }

  assert {
    condition     = length(data.tencentcloud_tione_notebooks.filtered.notebook_set) == 0 && length(output.notebook_ids) == 0 && length(output.notebook_resource_cpus) == 0
    error_message = "notebook_set reference and its outputs should resolve to an empty list"
  }
}
