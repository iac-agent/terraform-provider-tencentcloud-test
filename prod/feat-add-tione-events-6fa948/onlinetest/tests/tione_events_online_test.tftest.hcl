# Online tests for the `tencentcloud_tione_events` data source
# (DescribeEvents, tione v20211111).
#
# No override / mock is used: each run queries the real cloud API. The data
# source is a pure read — nothing is created, so `terraform test` leaves no
# residue behind. A fresh account may legitimately have no events in the
# queried window, so item-level asserts are written with `alltrue([...])`
# (which holds for an empty list) and never require content to be non-empty.

run "query_events_minimal" {
  command = apply

  variables {
    service       = "TRAIN"
    ti_project_id = null
    service_id    = null
    start_time    = null
    end_time      = null
    order         = null
    order_field   = null
    filter_name   = null
    filter_value  = null
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_events.this.id != null && data.tencentcloud_tione_events.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_events.this.id}"
  }

  # --- only required `service` is configured and echoed back ---
  assert {
    condition     = data.tencentcloud_tione_events.this.service == "TRAIN"
    error_message = "service should keep the configured value TRAIN, got: ${data.tencentcloud_tione_events.this.service}"
  }

  # --- events is always exposed as a list (empty is a valid answer) ---
  assert {
    condition     = data.tencentcloud_tione_events.this.events != null
    error_message = "events should be a non-null list even when no events are returned"
  }

  # --- every returned event item exposes the full computed field set ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_tione_events.this.events :
      can(item.id) && can(item.message) && can(item.first_timestamp) && can(item.last_timestamp) &&
      can(item.count) && can(item.type) && can(item.resource_kind) && can(item.resource_name)
    ])
    error_message = "every returned event item should expose id, message, first_timestamp, last_timestamp, count, type, resource_kind, resource_name"
  }
}

run "query_events_full_params" {
  command = apply

  variables {
    service       = "NOTEBOOK"
    ti_project_id = "0"
    service_id    = "ai-online-6fa948-inst"
    start_time    = "2024-11-14T16:00:00+08:00"
    end_time      = "2024-11-14T17:00:00+08:00"
    order         = "DESC"
    order_field   = "LastTimestamp"
    filter_name   = "Type"
    filter_value  = "Normal"
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_events.this.id != null && data.tencentcloud_tione_events.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_events.this.id}"
  }

  # --- all query inputs are echoed back unchanged ---
  assert {
    condition     = data.tencentcloud_tione_events.this.service == "NOTEBOOK"
    error_message = "service should keep the configured value NOTEBOOK"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.ti_project_id == "0"
    error_message = "ti_project_id should keep the configured value 0"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.service_id == "ai-online-6fa948-inst"
    error_message = "service_id should keep the configured value"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.start_time == "2024-11-14T16:00:00+08:00" && data.tencentcloud_tione_events.this.end_time == "2024-11-14T17:00:00+08:00"
    error_message = "start_time / end_time should keep the configured RFC3339 values"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.order == "DESC" && data.tencentcloud_tione_events.this.order_field == "LastTimestamp"
    error_message = "order / order_field should keep the configured DESC / LastTimestamp values"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.filters[0].name == "Type" && data.tencentcloud_tione_events.this.filters[0].values == tolist([var.filter_value])
    error_message = "filters[0] should keep the configured Type filter with the configured value"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.filters[0].negative == false && data.tencentcloud_tione_events.this.filters[0].fuzzy == false
    error_message = "filters[0].negative / filters[0].fuzzy should keep the configured false flags"
  }

  # --- events list is returned by the real cloud ---
  assert {
    condition     = data.tencentcloud_tione_events.this.events != null
    error_message = "events should be a non-null list"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_tione_events.this.events :
      can(item.id) && can(item.message) && can(item.first_timestamp) && can(item.last_timestamp) &&
      can(item.count) && can(item.type) && can(item.resource_kind) && can(item.resource_name)
    ])
    error_message = "every returned event item should expose the documented event attributes"
  }
}

run "query_events_asc_resource_kind_filter" {
  command = apply

  variables {
    service       = "INFER"
    ti_project_id = null
    service_id    = "ai-online-6fa948-infer"
    start_time    = null
    end_time      = null
    order         = "ASC"
    order_field   = "FirstTimestamp"
    filter_name   = "ResourceKind"
    filter_value  = "Pod"
  }

  # --- data source read identity ---
  assert {
    condition     = data.tencentcloud_tione_events.this.id != null && data.tencentcloud_tione_events.this.id != ""
    error_message = "data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_events.this.id}"
  }

  # --- order / order_field / filter inputs are echoed back ---
  assert {
    condition     = data.tencentcloud_tione_events.this.service == "INFER"
    error_message = "service should keep the configured value INFER"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.order == "ASC" && data.tencentcloud_tione_events.this.order_field == "FirstTimestamp"
    error_message = "order / order_field should keep the configured ASC / FirstTimestamp values"
  }

  assert {
    condition     = data.tencentcloud_tione_events.this.filters[0].name == "ResourceKind" && data.tencentcloud_tione_events.this.filters[0].values == tolist(["Pod"])
    error_message = "filters[0] should keep the configured ResourceKind filter with value Pod"
  }

  # --- events list is returned by the real cloud ---
  assert {
    condition     = data.tencentcloud_tione_events.this.events != null
    error_message = "events should be a non-null list"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_tione_events.this.events :
      can(item.id) && can(item.message) && can(item.first_timestamp) && can(item.last_timestamp) && can(item.count) && can(item.type)
    ])
    error_message = "every returned event item should expose the documented event attributes"
  }
}
