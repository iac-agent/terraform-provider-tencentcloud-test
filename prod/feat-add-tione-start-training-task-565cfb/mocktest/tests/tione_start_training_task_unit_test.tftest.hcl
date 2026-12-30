# Mock tests for the tencentcloud_tione_start_training_task action
# (StartTrainingTask, tione v20211111).
#
# Authoritative shape (IACP interface tree + provider action schema):
#   * `id`            string Required -> StartTrainingTask.Id (训练任务ID);
#   * `ti_project_id` string Optional -> StartTrainingTask.TiProjectId
#     (TI工作空间ID; required only for non-default workspaces);
#   * `timeouts { invoke = "..." }`   -> Optional framework timeouts block.
#   * An action holds no state and exposes no referenceable attributes, so
#     action.* references are not allowed in assert conditions (Terraform only
#     permits them inside a resource lifecycle actions list). Assertions are
#     therefore placed on the trigger resources / outputs.
#
# Mock mode never executes the provider Invoke (mock_provider replaces the
# action call); the value of these runs is the schema validation Terraform
# performs on plan, plus trigger wiring / output resolution on apply.
#
# The Required-argument negative (neg_id) is verified from the command line
# (see negatives/ + run_negatives.sh), because "Missing required argument" is
# a Terraform core config error that expect_failures cannot capture.

mock_provider "tencentcloud" {
  alias = "mock"
}

# Schema check: minimal config with only the Required `id`; Optional
# ti_project_id omitted must pass plan (the action config is validated
# against the provider's real action schema during plan).
run "plan_minimal_configuration" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }
}

# Schema check: full config with Optional ti_project_id, and the custom
# timeouts block must be accepted at plan.
run "plan_full_configuration" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }
}

# Apply through mock_provider: the trigger resources are created and fire all
# three actions via lifecycle.action_trigger without any real cloud call.
run "invoke_action_apply" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.full_trigger.id != null && terraform_data.full_trigger.id != "" && terraform_data.full_trigger.output == "start tione training task (full)"
    error_message = "full trigger resource should have been created so the full action fired"
  }

  assert {
    condition     = terraform_data.minimal_trigger.id != null && terraform_data.minimal_trigger.id != "" && terraform_data.minimal_trigger.output == "start tione training task (minimal)"
    error_message = "minimal trigger resource should have been created so the minimal action fired"
  }

  assert {
    condition     = terraform_data.timeouts_trigger.id != null && terraform_data.timeouts_trigger.id != "" && terraform_data.timeouts_trigger.output == "start tione training task (timeouts)"
    error_message = "timeouts trigger resource should have been created so the timeouts action fired"
  }

  assert {
    condition     = output.trigger_summary == "3 triggers wired to tencentcloud_tione_start_training_task"
    error_message = "output wiring for the action trigger resources should resolve"
  }
}

# Re-apply: trigger resources stay stable and the one-time action does not
# re-fire (action_trigger only fires on after_create).
run "reapply_is_stable" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.full_trigger.id != null && terraform_data.minimal_trigger.id != null && terraform_data.timeouts_trigger.id != null
    error_message = "trigger resources should still exist after re-apply"
  }
}
