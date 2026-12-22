# Online tests for the `tencentcloud_tione_logs` data source
# (DescribeLogs, tione v20211111).
#
# No override / mock is used: each run queries the real cloud API. The data
# source is a pure read — nothing is created, so `terraform test` leaves no
# residue behind. A fresh account may legitimately have no logs in the queried
# window, so item-level asserts are written with `alltrue([...])` (which holds
# for an empty list) and never require content to be non-empty.

run "query_logs_minimal" {
  command = apply

  variables {
    service        = "TRAIN"
    ti_project_id  = null
    start_time     = null
    end_time       = null
    service_id     = null
    pod_name       = null
    order          = null
    order_field    = null
    log_stream     = null
    filter_keyword = null
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.id != null && data.tencentcloud_tione_logs.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_logs.this.id}"
  }

  # --- only required `service` is configured and echoed back ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.service == "TRAIN"
    error_message = "service should keep the configured value TRAIN, got: ${data.tencentcloud_tione_logs.this.service}"
  }

  # --- content is always exposed as a list (empty is a valid answer) ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.content != null
    error_message = "content should be a non-null list even when no logs are returned"
  }

  # --- every returned log item exposes the full computed field set ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_tione_logs.this.content :
      can(item.id) && can(item.message) && can(item.pod_name) && can(item.timestamp) && can(item.pkg_id) && can(item.pkg_log_id)
    ])
    error_message = "every returned log item should expose id, message, pod_name, timestamp, pkg_id, pkg_log_id"
  }
}

run "query_logs_full_params" {
  command = apply

  variables {
    service        = "NOTEBOOK"
    ti_project_id  = "0"
    start_time     = "2024-11-14T16:00:00+08:00"
    end_time       = "2024-11-14T17:00:00+08:00"
    service_id     = "ai-online-11d48e-inst"
    pod_name       = "ai-online-11d48e*"
    order          = "DESC"
    order_field    = "Timestamp"
    log_stream     = "stdout"
    filter_keyword = "ai-online-11d48e"
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.id != null && data.tencentcloud_tione_logs.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_logs.this.id}"
  }

  # --- all query inputs are echoed back unchanged ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.service == "NOTEBOOK"
    error_message = "service should keep the configured value NOTEBOOK"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.ti_project_id == "0"
    error_message = "ti_project_id should keep the configured value 0"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.start_time == "2024-11-14T16:00:00+08:00" && data.tencentcloud_tione_logs.this.end_time == "2024-11-14T17:00:00+08:00"
    error_message = "start_time / end_time should keep the configured RFC3339 values"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.service_id == "ai-online-11d48e-inst"
    error_message = "service_id should keep the configured value"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.pod_name == "ai-online-11d48e*"
    error_message = "pod_name should keep the configured value"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.order == "DESC" && data.tencentcloud_tione_logs.this.order_field == "Timestamp"
    error_message = "order / order_field should keep the configured DESC / Timestamp values"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.log_stream == "stdout"
    error_message = "log_stream should keep the configured value stdout"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.filters[0].name == "Key" && data.tencentcloud_tione_logs.this.filters[0].values == tolist([var.filter_keyword])
    error_message = "filters[0] should keep the configured Key filter with the configured keyword"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.filters[0].negative == false && data.tencentcloud_tione_logs.this.filters[0].fuzzy == false
    error_message = "filters[0].negative / filters[0].fuzzy should keep the configured false flags"
  }

  # --- content list is returned by the real cloud ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.content != null
    error_message = "content should be a non-null list"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_tione_logs.this.content :
      can(item.id) && can(item.message) && can(item.pod_name) && can(item.timestamp)
    ])
    error_message = "every returned log item should expose the documented content attributes"
  }
}

run "query_logs_asc_order_filter" {
  command = apply

  variables {
    service        = "INFER"
    ti_project_id  = null
    start_time     = null
    end_time       = null
    service_id     = "ai-online-11d48e-infer"
    pod_name       = null
    order          = "ASC"
    order_field    = "Timestamp"
    log_stream     = "stderr"
    filter_keyword = "ai-online-11d48e-error"
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.id != null && data.tencentcloud_tione_logs.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_logs.this.id}"
  }

  # --- order / log_stream / filter inputs are echoed back ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.service == "INFER"
    error_message = "service should keep the configured value INFER"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.order == "ASC" && data.tencentcloud_tione_logs.this.order_field == "Timestamp"
    error_message = "order / order_field should keep the configured ASC / Timestamp values"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.log_stream == "stderr"
    error_message = "log_stream should keep the configured value stderr"
  }

  assert {
    condition     = data.tencentcloud_tione_logs.this.filters[0].name == "Key" && data.tencentcloud_tione_logs.this.filters[0].values == tolist(["ai-online-11d48e-error"])
    error_message = "filters[0] should keep the configured Key filter with the configured keyword"
  }

  # --- content list is returned by the real cloud ---
  assert {
    condition     = data.tencentcloud_tione_logs.this.content != null
    error_message = "content should be a non-null list"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_tione_logs.this.content :
      can(item.id) && can(item.message) && can(item.pod_name) && can(item.timestamp) && can(item.pkg_id) && can(item.pkg_log_id)
    ])
    error_message = "every returned log item should expose id, message, pod_name, timestamp, pkg_id, pkg_log_id"
  }
}
