# Online tests for the tencentcloud_tione_notebooks data source
# (DescribeNotebooks, tione v20211111).
#
# The data source is read-only: it only calls DescribeNotebooks and creates no
# cloud resources, so these tests produce no residue and need no destroy.
# No override_data / mock values are used: every run applies the data blocks
# against the real cloud API and asserts the real DescribeNotebooks response.
#   run 1: unfiltered query (Read path) — id token non-empty, echo of the
#          defaults, well-formed notebook_set returned by the cloud;
#   run 2: filtered + sorted query — the configured order / order_field /
#          filters are echoed into state unchanged and every returned notebook
#          matches the Status filter.

run "query_all_notebooks" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition     = data.tencentcloud_tione_notebooks.all.id != null && data.tencentcloud_tione_notebooks.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_notebooks.all.id}"
  }

  # --- the optional query inputs left unset stay null in state ---
  assert {
    condition     = data.tencentcloud_tione_notebooks.all.ti_project_id == null
    error_message = "ti_project_id was not configured and should stay null in state, got: ${data.tencentcloud_tione_notebooks.all.ti_project_id}"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.all.order == null && data.tencentcloud_tione_notebooks.all.order_field == null
    error_message = "order / order_field were not configured and should stay null in state, got order=${data.tencentcloud_tione_notebooks.all.order} order_field=${data.tencentcloud_tione_notebooks.all.order_field}"
  }

  # --- notebook_set is always a well-formed list (may legitimately be empty) ---
  assert {
    condition     = data.tencentcloud_tione_notebooks.all.notebook_set != null
    error_message = "notebook_set should be a list (empty when the account has no notebook), got null"
  }

  # --- every returned notebook carries the key identity attributes ---
  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.id != null && nb.id != ""
    ])
    error_message = "every returned notebook should carry a non-empty id, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.all.notebook_set : nb.id])}"
  }

  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.name != null && nb.name != ""
    ])
    error_message = "every returned notebook should carry a non-empty name, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.all.notebook_set : nb.name])}"
  }

  # --- the computed status / charge_type fields are read back from the cloud ---
  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.status != null && contains(["Starting", "Running", "Stopped", "Stopping", "Failed", "SubmitFailed"], nb.status)
    ])
    error_message = "every returned notebook status should be one of the documented enum values, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.all.notebook_set : nb.status])}"
  }

  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.charge_type != null && contains(["PREPAID", "POSTPAID_BY_HOUR"], nb.charge_type)
    ])
    error_message = "every returned notebook charge_type should be PREPAID or POSTPAID_BY_HOUR, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.all.notebook_set : nb.charge_type])}"
  }

  # --- nested computed objects / lists are mapped with the right shapes ---
  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.resource_conf == null || can(nb.resource_conf.cpu) && can(nb.resource_conf.memory)
    ])
    error_message = "every returned notebook should expose a resource_conf object with cpu / memory (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.tags == null || (can(nb.tags) && (length(nb.tags) == 0 || can(nb.tags[0].tag_key)))
    ])
    error_message = "every returned notebook should expose tags as a list of {tag_key, tag_value} objects (or null when the API omits it)"
  }

  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.all.notebook_set :
      nb.create_time != null && nb.create_time != ""
    ])
    error_message = "every returned notebook should carry a non-empty create_time, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.all.notebook_set : nb.create_time])}"
  }
}

run "query_filtered_notebooks" {
  command = apply

  # --- identity of the filtered data source read ---
  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.id != null && data.tencentcloud_tione_notebooks.filtered.id != ""
    error_message = "the filtered data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_notebooks.filtered.id}"
  }

  # --- the configured sort options are echoed into state unchanged ---
  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.order == "DESC"
    error_message = "order should keep the configured value DESC, got: ${data.tencentcloud_tione_notebooks.filtered.order}"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.order_field == "CreateTime"
    error_message = "order_field should keep the configured value CreateTime, got: ${data.tencentcloud_tione_notebooks.filtered.order_field}"
  }

  # --- the configured filter is echoed into state unchanged ---
  assert {
    condition     = length(data.tencentcloud_tione_notebooks.filtered.filters) == 1 && data.tencentcloud_tione_notebooks.filtered.filters[0].name == "Status"
    error_message = "filters[0].name should keep the configured value Status, got: ${jsonencode(data.tencentcloud_tione_notebooks.filtered.filters)}"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.filters[0].values == tolist([var.notebook_status_filter])
    error_message = "filters[0].values should keep the configured value ${jsonencode([var.notebook_status_filter])}, got: ${jsonencode(data.tencentcloud_tione_notebooks.filtered.filters[0].values)}"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.filtered.filters[0].negative == false && data.tencentcloud_tione_notebooks.filtered.filters[0].fuzzy == false
    error_message = "filters[0].negative / filters[0].fuzzy should keep the configured false flags"
  }

  # --- read-back consistency: every notebook of the filtered view matches the
  #     Status filter (empty result is legitimate when no notebook has that status) ---
  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.filtered.notebook_set :
      nb.status == var.notebook_status_filter
    ])
    error_message = "every returned notebook of the filtered view should have status ${var.notebook_status_filter}, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.filtered.notebook_set : nb.status])}"
  }

  # --- every notebook of the filtered view still carries a non-empty id / name ---
  assert {
    condition = alltrue([
      for nb in data.tencentcloud_tione_notebooks.filtered.notebook_set :
      nb.id != null && nb.id != "" && nb.name != null && nb.name != ""
    ])
    error_message = "every returned notebook of the filtered view should carry a non-empty id and name"
  }
}
