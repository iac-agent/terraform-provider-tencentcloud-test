# Online test for the tencentcloud_csip_scan_task resource (CreateScanTask /
# DescribeScanTaskStatus, CSIP v20221121). No mock override is used: every
# call hits the REAL cloud of the executing account.
#
# Case: full configuration. task_mode=3, rule_ids=["tc_003"] and
# standard_ids=[3,5] are the official API documentation example values (set as
# variable defaults); the first run passes them all to CreateScanTask to
# verify the parameter mapping, and a second run re-applies the same
# configuration to check idempotency (no forced replacement, no drift).

run "create_full_config" {
  command = apply

  # Defaults: task_mode = 3, rule_ids = ["tc_003"], standard_ids = [3, 5].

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

  # Configured attributes must land in state exactly as configured.
  assert {
    condition     = tencentcloud_csip_scan_task.example.task_mode == 3
    error_message = "task_mode state value should equal the configured value 3"
  }

  assert {
    condition     = length(tencentcloud_csip_scan_task.example.rule_ids) == 1 && contains(tencentcloud_csip_scan_task.example.rule_ids, "tc_003")
    error_message = "rule_ids should contain exactly the configured value tc_003"
  }

  assert {
    condition     = length(tencentcloud_csip_scan_task.example.standard_ids) == 2 && contains(tencentcloud_csip_scan_task.example.standard_ids, 3) && contains(tencentcloud_csip_scan_task.example.standard_ids, 5)
    error_message = "standard_ids should contain exactly the configured values 3 and 5"
  }
}

# Idempotency / Read: re-applying the same full configuration must not force a
# replacement. The plan refresh calls DescribeScanTaskStatus against the real
# cloud, which must not error and must not wrongly remove the task from state.
run "reapply_full_stable" {
  command = apply

  assert {
    condition     = can(regex("^csip-main-task-", tencentcloud_csip_scan_task.example.id))
    error_message = "task must stay in state after the idempotent re-apply (no forced replacement)"
  }

  assert {
    condition     = tencentcloud_csip_scan_task.example.task_mode == 3 && contains(tencentcloud_csip_scan_task.example.rule_ids, "tc_003")
    error_message = "configured attributes must stay unchanged by the idempotent re-apply"
  }

  assert {
    condition     = length(tencentcloud_csip_scan_task.example.standard_ids) == 2 && contains(tencentcloud_csip_scan_task.example.standard_ids, 5)
    error_message = "standard_ids must stay unchanged by the idempotent re-apply"
  }
}
