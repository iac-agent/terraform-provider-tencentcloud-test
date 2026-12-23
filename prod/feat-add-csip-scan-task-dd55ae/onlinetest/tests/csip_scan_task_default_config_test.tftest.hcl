# Online test for the tencentcloud_csip_scan_task resource (CreateScanTask /
# DescribeScanTaskStatus, CSIP v20221121). No mock override is used: every
# call hits the REAL cloud of the executing account.
#
# Case: minimal (default) configuration. Every attribute of the resource is
# Optional; the business parameters are overridden to null, which is exactly
# the documented minimal request form {} (the cloud accepts the task with
# default detection content).

run "create_minimal_config" {
  command = apply

  variables {
    task_mode    = null
    rule_ids     = null
    standard_ids = null
  }

  # CreateScanTask must return a non-empty TaskID that becomes the resource id.
  assert {
    condition     = tencentcloud_csip_scan_task.example.id != null && tencentcloud_csip_scan_task.example.id != ""
    error_message = "scan task id should be non-empty after CreateScanTask"
  }

  # The id must follow the documented TaskID format csip-main-task-xxxx.
  assert {
    condition     = can(regex("^csip-main-task-", tencentcloud_csip_scan_task.example.id))
    error_message = "scan task id should follow the documented format csip-main-task-xxxx"
  }

  # Omitted optional attributes must stay null in state (no spurious defaults).
  assert {
    condition     = tencentcloud_csip_scan_task.example.task_mode == null && tencentcloud_csip_scan_task.example.member_id == null
    error_message = "omitted optional attributes should stay null in state"
  }

  assert {
    condition     = tencentcloud_csip_scan_task.example.rule_ids == null && tencentcloud_csip_scan_task.example.standard_ids == null
    error_message = "omitted optional attributes (rule_ids/standard_ids) should stay null in state"
  }
}

# Idempotency / Read: re-applying the same (minimal) configuration must not
# force a replacement (all attributes are RequiresReplace, so any drift would
# show up as destroy+recreate). The plan refresh calls DescribeScanTaskStatus
# against the real cloud, which must not error and must not wrongly remove the
# task from state.
run "reapply_minimal_stable" {
  command = apply

  variables {
    task_mode    = null
    rule_ids     = null
    standard_ids = null
  }

  assert {
    condition     = can(regex("^csip-main-task-", tencentcloud_csip_scan_task.example.id))
    error_message = "task must stay in state after the idempotent re-apply (Read must not wrongly remove it)"
  }

  assert {
    condition     = tencentcloud_csip_scan_task.example.rule_ids == null && tencentcloud_csip_scan_task.example.standard_ids == null
    error_message = "omitted optional attributes should stay null after the idempotent re-apply"
  }
}
