# Mock the CreateScanTask response TaskID (the resource id) for the full
# configuration; the remaining attributes keep their configured values.
override_resource {
  target = tencentcloud_csip_scan_task.full
  values = {
    id = "csip-main-task-mock0001"
  }
}

override_resource {
  target = tencentcloud_csip_scan_task.minimal
  values = {
    id = "csip-main-task-mock0002"
  }
}

# Schema validation: the full configuration (every optional attribute set)
# must be accepted at plan time.
run "plan_full_config" {
  command = plan

  assert {
    condition     = tencentcloud_csip_scan_task.full.task_mode == 1
    error_message = "task_mode should be the configured value 1 after plan"
  }

  assert {
    condition     = length(tencentcloud_csip_scan_task.full.member_id) == 2 && length(tencentcloud_csip_scan_task.full.rule_ids) == 2
    error_message = "member_id and rule_ids should each contain 2 configured elements"
  }

  assert {
    condition     = length(tencentcloud_csip_scan_task.full.standard_ids) == 2
    error_message = "standard_ids should contain 2 configured elements"
  }
}

# Schema validation: an empty block (all Optional attributes omitted) must be
# accepted at plan time.
run "plan_minimal_config" {
  command = plan

  assert {
    condition     = tencentcloud_csip_scan_task.minimal.member_id == null && tencentcloud_csip_scan_task.minimal.task_mode == null
    error_message = "omitted optional attributes should be null in the plan"
  }
}

# Apply with the override mock: the config is accepted by the provider,
# the mocked TaskID becomes the state id, and outputs resolve.
run "apply_full_mocked" {
  command = apply

  assert {
    condition     = tencentcloud_csip_scan_task.full.id == "csip-main-task-mock0001"
    error_message = "id should be the mocked CreateScanTask TaskID"
  }

  assert {
    condition     = tencentcloud_csip_scan_task.full.task_mode == 1 && contains(tencentcloud_csip_scan_task.full.rule_ids, "rule-mock-0002")
    error_message = "task_mode / rule_ids should keep the configured values after apply"
  }

  assert {
    condition     = contains(tencentcloud_csip_scan_task.full.member_id, "member-mock-1001") && contains(tencentcloud_csip_scan_task.full.standard_ids, 1002)
    error_message = "member_id / standard_ids should keep the configured values after apply"
  }

  assert {
    condition     = output.scan_task_id == "csip-main-task-mock0001"
    error_message = "scan_task_id output should resolve to the mocked task id"
  }
}

# Apply the minimal configuration with the override mock: an empty config is
# accepted end to end.
run "apply_minimal_mocked" {
  command = apply

  assert {
    condition     = tencentcloud_csip_scan_task.minimal.id == "csip-main-task-mock0002"
    error_message = "minimal scan task id should be the mocked TaskID"
  }
}
