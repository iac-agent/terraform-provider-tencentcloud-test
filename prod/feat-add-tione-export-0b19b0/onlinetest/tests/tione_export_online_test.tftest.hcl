# Online tests for the `tencentcloud_tione_export` resource
# (CreateExport / DescribeExport / DeleteExport, tione v20211111).
#
# No override / mock is used: every run hits the real cloud API. CreateExport
# returns the ExportId (resource id) and is polled through DescribeExport until
# the task reaches a terminal status; Read calls DescribeExport with the
# tracked id; Delete calls DeleteExport and waits until the task is no longer
# readable. Every object created here is owned by this configuration and is
# destroyed at the end of `terraform test`, leaving no cloud-side residue.
#
# All configurable attributes carry a RequiresReplace plan modifier (the
# resource has no update API), so there is no Update run block: changing any
# attribute would destroy and recreate the export task instead of updating it.
# The `timeouts` block is the only mutable attribute and does not change any
# cloud-side value, so the second run block covers the minimal configuration
# instead.

run "create_full_export_task" {
  command = apply

  # --- identity returned by CreateExport ---
  assert {
    condition     = tencentcloud_tione_export.full.id != null && tencentcloud_tione_export.full.id != ""
    error_message = "id should be the non-empty ExportId returned by CreateExport, got: ${tencentcloud_tione_export.full.id}"
  }

  # --- configured create arguments present in state ---
  assert {
    condition     = tencentcloud_tione_export.full.service == "TRAIN"
    error_message = "service should keep the configured value TRAIN, got: ${tencentcloud_tione_export.full.service}"
  }

  assert {
    condition     = tencentcloud_tione_export.full.ti_project_id == "0"
    error_message = "ti_project_id should keep the configured value 0, got: ${tencentcloud_tione_export.full.ti_project_id}"
  }

  assert {
    condition     = tencentcloud_tione_export.full.service_id == "ai-online-0b19b0-inst"
    error_message = "service_id should keep the configured value, got: ${tencentcloud_tione_export.full.service_id}"
  }

  assert {
    condition     = tencentcloud_tione_export.full.start_time == "2024-11-14T16:00:00+08:00" && tencentcloud_tione_export.full.end_time == "2024-11-14T17:00:00+08:00"
    error_message = "start_time / end_time should keep the configured RFC3339 values"
  }

  assert {
    condition     = tencentcloud_tione_export.full.format == "csv"
    error_message = "format should keep the configured value csv, got: ${tencentcloud_tione_export.full.format}"
  }

  assert {
    condition     = tencentcloud_tione_export.full.pod_name == "ai-online-0b19b0*"
    error_message = "pod_name should keep the configured value, got: ${tencentcloud_tione_export.full.pod_name}"
  }

  assert {
    condition     = tencentcloud_tione_export.full.job_category == "FullManagedJob" && tencentcloud_tione_export.full.instance_type == "INFER"
    error_message = "job_category / instance_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_tione_export.full.instance_id == "ms-ai-online-0b19b0-1"
    error_message = "instance_id should keep the configured value, got: ${tencentcloud_tione_export.full.instance_id}"
  }

  assert {
    condition     = tencentcloud_tione_export.full.type == "USER"
    error_message = "type should keep the configured value USER, got: ${tencentcloud_tione_export.full.type}"
  }

  # --- output derived from the computed identity ---
  assert {
    condition     = output.full_id == tencentcloud_tione_export.full.id
    error_message = "output.full_id should resolve to the created export task id"
  }
}

run "create_minimal_export_task" {
  command = apply

  # --- identity returned by CreateExport for the minimal configuration ---
  assert {
    condition     = tencentcloud_tione_export.minimal.id != null && tencentcloud_tione_export.minimal.id != ""
    error_message = "minimal export task id should be the non-empty ExportId returned by CreateExport, got: ${tencentcloud_tione_export.minimal.id}"
  }

  assert {
    condition     = tencentcloud_tione_export.minimal.id != tencentcloud_tione_export.full.id
    error_message = "minimal and full configurations must create two distinct export tasks"
  }

  # --- only Required `service` is configured; omitted Optional attributes stay null ---
  assert {
    condition     = tencentcloud_tione_export.minimal.service == "TRAIN"
    error_message = "service should keep the configured value TRAIN, got: ${tencentcloud_tione_export.minimal.service}"
  }

  assert {
    condition     = tencentcloud_tione_export.minimal.ti_project_id == null && tencentcloud_tione_export.minimal.service_id == null && tencentcloud_tione_export.minimal.start_time == null && tencentcloud_tione_export.minimal.end_time == null
    error_message = "omitted Optional attributes must stay null in state"
  }

  assert {
    condition     = tencentcloud_tione_export.minimal.format == null && tencentcloud_tione_export.minimal.pod_name == null && tencentcloud_tione_export.minimal.job_category == null && tencentcloud_tione_export.minimal.instance_type == null && tencentcloud_tione_export.minimal.instance_id == null && tencentcloud_tione_export.minimal.type == null
    error_message = "omitted Optional attributes must stay null in state"
  }

  # --- the previously created full export task is still tracked (Read path) ---
  assert {
    condition     = tencentcloud_tione_export.full.id != "" && tencentcloud_tione_export.full.format == "csv"
    error_message = "the full export task should remain readable across the second run"
  }

  assert {
    condition     = output.minimal_id == tencentcloud_tione_export.minimal.id
    error_message = "output.minimal_id should resolve to the minimal export task id"
  }
}
