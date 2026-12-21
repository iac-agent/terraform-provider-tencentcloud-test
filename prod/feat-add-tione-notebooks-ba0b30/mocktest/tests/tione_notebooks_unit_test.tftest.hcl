# Mock tests for the tencentcloud_tione_notebooks data source
# (DescribeNotebooks, tione v20211111).
#
# All request parameters (ti_project_id / order / order_field / filters /
# tag_filters) are Optional, and notebook_set is Computed. In override mode the
# provider Read is not executed, and override_data cannot build a list-of-object
# value for a framework ListNestedAttribute; field mapping is covered by the
# provider's Go unit tests.

override_data {
  target = data.tencentcloud_tione_notebooks.all
  values = {}
}

override_data {
  target = data.tencentcloud_tione_notebooks.filtered
  values = {}
}

# Schema check: every request parameter is Optional, so a data block with no
# arguments must pass plan.
run "plan_minimal" {
  command = plan
}

run "query_all_notebooks" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_notebooks.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_notebooks.all.notebook_set) == 0
    error_message = "notebook_set should be an empty list under override_data (list-of-object not mockable)"
  }
}

run "query_filtered_notebooks" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.id != ""
    error_message = "filtered data source id should be a non-empty generated token"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.ti_project_id == "tf-test-ti-project"
    error_message = "ti_project_id should keep the configured workspace id"
  }

  assert {
    condition = data.tencentcloud_tione_notebooks.filtered.order == "ASC" && data.tencentcloud_tione_notebooks.filtered.order_field == "CreateTime"
    error_message = "order / order_field should keep the configured sort options"
  }

  assert {
    condition = data.tencentcloud_tione_notebooks.filtered.filters[0].name == "Status" && data.tencentcloud_tione_notebooks.filtered.filters[0].values == tolist(["Running"]) && data.tencentcloud_tione_notebooks.filtered.filters[0].negative == false && data.tencentcloud_tione_notebooks.filtered.filters[0].fuzzy == false
    error_message = "filters should keep the configured name / values / negative / fuzzy"
  }

  assert {
    condition = data.tencentcloud_tione_notebooks.filtered.tag_filters[0].tag_key == "env" && data.tencentcloud_tione_notebooks.filtered.tag_filters[0].tag_values == tolist(["test"])
    error_message = "tag_filters should keep the configured tag_key / tag_values"
  }

  assert {
    condition     = length(data.tencentcloud_tione_notebooks.filtered.notebook_set) == 0
    error_message = "filtered notebook_set should be an empty list under override_data"
  }
}
