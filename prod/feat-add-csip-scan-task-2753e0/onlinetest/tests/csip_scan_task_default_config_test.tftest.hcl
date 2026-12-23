# Online test for the tencentcloud_csip_scan_task action (CreateScanTask,
# CSIP 2022-11-21). No mock override is used: the action is invoked against
# the REAL cloud of the executing account.
#
# Case: default (minimal) configuration. Every action attribute is Optional;
# all business parameters are overridden to null, which is exactly the
# documented minimal request form {} (official doc example: an empty body
# returns a created TaskID, i.e. the cloud accepts the task with default
# detection content).

run "invoke_default_config" {
  command = apply

  variables {
    task_mode    = null
    rule_ids     = null
    standard_ids = null
  }

  # The trigger resource was created, so the empty-config invocation of the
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
