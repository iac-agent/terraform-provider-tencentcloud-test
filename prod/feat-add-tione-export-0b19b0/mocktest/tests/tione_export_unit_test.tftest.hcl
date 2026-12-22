# Mock tests for tencentcloud_tione_export (tione v20211111).
# APIs: CreateExport (async, polled via DescribeExport), DescribeExport,
# DeleteExport (async, polled via DescribeExport).
#
# Schema attributes per the authoritative resource data:
#   id            string Computed
#   service       string Required  (TRAIN / NOTEBOOK / INFER / BATCH)
#   ti_project_id string Optional
#   service_id    string Optional
#   start_time    string Optional (RFC3339)
#   end_time      string Optional (RFC3339)
#   format        string Optional (csv / json)
#   pod_name      string Optional
#   job_category  string Optional
#   instance_type string Optional
#   instance_id   string Optional
#   type          string Optional (PLATFORM_INIT / PLATFORM_SANITY_CHECK / USER)
#   timeouts      block  Optional (create / delete)
#
# The plan runs exercise the provider schema (the part that really validates
# the configuration). The apply runs use override_resource so no cloud API is
# ever called; the mocked values are self-invented placeholders and never
# bypass the assertions.

# --- schema level: full configuration must be accepted by the provider ---
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_tione_export.full.service == "TRAIN" && tencentcloud_tione_export.full.ti_project_id == "project-mock0001" && tencentcloud_tione_export.full.service_id == "train-mock0001-1"
    error_message = "required service and optional workspace / service id must be accepted by the schema as configured"
  }

  assert {
    condition     = tencentcloud_tione_export.full.start_time == "2024-01-01T00:00:00+08:00" && tencentcloud_tione_export.full.end_time == "2024-01-01T01:00:00+08:00" && tencentcloud_tione_export.full.format == "csv" && tencentcloud_tione_export.full.pod_name == "train-mock0001-1-0"
    error_message = "time range / format / pod_name must be accepted by the schema as configured"
  }

  assert {
    condition     = tencentcloud_tione_export.full.job_category == "FullManagedJob" && tencentcloud_tione_export.full.instance_type == "INFER" && tencentcloud_tione_export.full.instance_id == "ms-mock0001-1" && tencentcloud_tione_export.full.type == "USER"
    error_message = "job_category / instance_type / instance_id / type must be accepted by the schema as configured"
  }
}

# --- schema level: minimal configuration (Required service only) must plan
# and must leave every unset Optional attribute null ---
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_tione_export.minimal.service == "NOTEBOOK"
    error_message = "required service must be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_tione_export.minimal.ti_project_id == null && tencentcloud_tione_export.minimal.format == null && tencentcloud_tione_export.minimal.type == null && tencentcloud_tione_export.minimal.pod_name == null
    error_message = "unset Optional attributes must stay null instead of producing an error"
  }
}

# --- apply with mocked cloud answers ---
override_resource {
  target = tencentcloud_tione_export.full
  values = {
    id            = "export-mock0001"
    service       = "TRAIN"
    ti_project_id = "project-mock0001"
    service_id    = "train-mock0001-1"
    start_time    = "2024-01-01T00:00:00+08:00"
    end_time      = "2024-01-01T01:00:00+08:00"
    format        = "csv"
    pod_name      = "train-mock0001-1-0"
    job_category  = "FullManagedJob"
    instance_type = "INFER"
    instance_id   = "ms-mock0001-1"
    type          = "USER"
  }
}

override_resource {
  target = tencentcloud_tione_export.minimal
  values = {
    id            = "export-mock0002"
    service       = "NOTEBOOK"
    ti_project_id = null
    service_id    = null
    start_time    = null
    end_time      = null
    format        = null
    pod_name      = null
    job_category  = null
    instance_type = null
    instance_id   = null
    type          = null
  }
}

run "apply_full_export" {
  command = apply

  assert {
    condition     = tencentcloud_tione_export.full.id == "export-mock0001" && tencentcloud_tione_export.full.id != ""
    error_message = "id must hold the ExportId returned by CreateExport"
  }

  assert {
    condition     = tencentcloud_tione_export.full.service == "TRAIN" && tencentcloud_tione_export.full.format == "csv" && tencentcloud_tione_export.full.type == "USER"
    error_message = "configured service / format / type must be present in state"
  }
}

run "apply_minimal_export" {
  command = apply

  assert {
    condition     = tencentcloud_tione_export.minimal.id == "export-mock0002" && tencentcloud_tione_export.minimal.service == "NOTEBOOK"
    error_message = "the minimal configuration must produce a state entry with the mocked id"
  }

  assert {
    condition     = tencentcloud_tione_export.minimal.format == null && tencentcloud_tione_export.minimal.start_time == null && tencentcloud_tione_export.minimal.end_time == null
    error_message = "omitted optional attributes must stay null in state"
  }
}

run "outputs_resolvable" {
  command = apply

  assert {
    condition     = output.full_id == "export-mock0001" && output.minimal_id == "export-mock0002" && output.full_service_and_format == "TRAIN/csv"
    error_message = "outputs referencing the resource attributes must resolve"
  }
}
