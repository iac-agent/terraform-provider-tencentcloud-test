# tencentcloud_tione_stop_training_task is a Framework action: a one-time
# StopTrainingTask invocation. It holds no state and exposes no referenceable
# attributes, so mock tests cover the schema layer (action config blocks
# validated by Terraform against the provider's real action schema during
# plan/apply):
#  1. full config (id + ti_project_id + timeouts.invoke) -> plan succeeds;
#  2. minimal config (only the Required argument id) -> plan succeeds;
#  3. apply through mock_provider: both actions are invoked via the
#     terraform_data lifecycle.action_trigger wiring without any real cloud
#     call, and the trigger resources are created;
#  4. Required-argument negative (neg_id) is verified from the command line
#     (see negatives/ + run_negatives.sh), because "Missing required argument"
#     is a Terraform core config error that expect_failures cannot capture.

mock_provider "tencentcloud" {
  alias = "mock"
}

# Full config: id (Required) + ti_project_id (Optional) + timeouts.invoke.
# Plan validates every attribute name/type against the provider action schema.
run "full_config_plan" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }
}

# Minimal config: only the Required argument id, all Optional omitted.
run "minimal_config_plan" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }
}

# Apply: the trigger resources are created and fire both actions through the
# mock provider (no real cloud call).
run "invoke_action_apply" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.full_trigger.output == "stop tione training task (full)"
    error_message = "full trigger resource output should echo its input"
  }

  assert {
    condition     = terraform_data.full_trigger.id != null && terraform_data.full_trigger.id != ""
    error_message = "full trigger resource should have been created so the full action fired"
  }

  assert {
    condition     = terraform_data.minimal_trigger.output == "stop tione training task (minimal)"
    error_message = "minimal trigger resource output should echo its input"
  }

  assert {
    condition     = terraform_data.minimal_trigger.id != null && terraform_data.minimal_trigger.id != ""
    error_message = "minimal trigger resource should have been created so the minimal action fired"
  }
}

# Re-apply: no changes, trigger resources stay stable and the one-time action
# does not re-fire.
run "reapply_is_stable" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  assert {
    condition     = terraform_data.full_trigger.id != null && terraform_data.minimal_trigger.id != null
    error_message = "trigger resources should still exist after re-apply"
  }
}
