# tencentcloud_csip_scan_task is a Framework action (one-time CreateScanTask
# invocation) with no state and no referenceable output attributes, so mock
# tests cover:
#  1. mock_provider "tencentcloud": invoking the action never calls the real
#     CSIP API;
#  2. the action block configuration (member_id, task_mode, rule_ids,
#     standard_ids) is validated by Terraform against the provider's real
#     action schema during plan/apply - unknown attribute names or wrong types
#     fail the run;
#  3. the triggering terraform_data resources are created, i.e. the
#     lifecycle.action_trigger wiring works end to end;
#  4. an empty config is accepted because every action attribute is Optional
#     (there are no Required attributes in the authoritative schema).

mock_provider "tencentcloud" {
  alias = "mock"
}

run "plan_full_config" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.full_scan.input == "create csip scan task with full config"
    error_message = "full-scan trigger resource input should match the configured operation"
  }
}

run "invoke_full_config" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.full_scan.id != null && terraform_data.full_scan.id != ""
    error_message = "trigger resource should have been created so the full-config action trigger fired"
  }

  assert {
    condition     = terraform_data.full_scan.output == "create csip scan task with full config"
    error_message = "full-scan trigger resource output should echo its input"
  }
}

run "invoke_default_config" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.default_scan.id != null && terraform_data.default_scan.id != ""
    error_message = "trigger resource should have been created so the empty-config action trigger fired"
  }

  assert {
    condition     = terraform_data.default_scan.output == "create csip scan task with default config"
    error_message = "default-scan trigger resource output should echo its input"
  }
}
