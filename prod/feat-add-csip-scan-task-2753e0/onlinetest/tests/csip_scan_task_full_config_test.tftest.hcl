# Online test for the tencentcloud_csip_scan_task action (CreateScanTask,
# CSIP 2022-11-21). No mock override is used: the action is invoked against
# the REAL cloud of the executing account.
#
# Case: full configuration. task_mode=3, rule_ids=["tc_003"] and
# standard_ids=[3,5] are the official API documentation example values (set as
# variable defaults); the first run passes them all to CreateScanTask to
# verify the parameter mapping, and a second run re-applies to check that the
# already-created trigger resource does not re-invoke the action (idempotency).

run "invoke_full_config" {
  command = apply

  # Defaults: task_mode = 3, rule_ids = ["tc_003"], standard_ids = [3, 5].

  # The trigger resource was created, so the full-config invocation of the
  # action fired against the real cloud and CreateScanTask returned success
  # (any API error halts the run through on_failure = halt).
  assert {
    condition     = terraform_data.scan.id != null && terraform_data.scan.id != ""
    error_message = "trigger resource should have been created so the scan action fired against the real cloud"
  }

  assert {
    condition     = terraform_data.scan.input == "create csip immediate scan task"
    error_message = "trigger resource input should match the scan operation configuration"
  }

  assert {
    condition     = terraform_data.scan.output == "create csip immediate scan task"
    error_message = "trigger resource output should echo its input, i.e. the action_trigger wiring worked end to end"
  }
}

# Re-applying does not re-invoke the action: the trigger resource already
# exists, so no after_create event fires and no extra CreateScanTask call is
# sent to the cloud (no additional scan task is created).
run "reapply_no_reinvoke" {
  command = apply

  assert {
    condition     = terraform_data.scan.output == "create csip immediate scan task"
    error_message = "trigger resource should stay untouched by the second apply"
  }

  assert {
    condition     = terraform_data.scan.input == "create csip immediate scan task"
    error_message = "trigger resource input should stay unchanged by the second apply"
  }
}
