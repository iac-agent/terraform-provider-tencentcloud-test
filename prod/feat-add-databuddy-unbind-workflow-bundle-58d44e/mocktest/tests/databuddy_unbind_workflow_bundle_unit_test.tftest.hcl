# Mock tests for tencentcloud_databuddy_unbind_workflow_bundle.
#
# The action is a Framework action (one-time UnbindWorkflowBundle invocation):
# it holds no state and exposes no referenceable attributes, so mock tests
# cover:
#  1. the action config block (workspace_id + workflow_id) is validated by
#     Terraform against the provider's real action schema during plan/apply -
#     wrong attribute names or a missing Required argument fail the run;
#  2. mock_provider "tencentcloud" ensures invoking the action never calls the
#     real DataBuddy API;
#  3. the triggering terraform_data resource is created, i.e. the
#     lifecycle.action_trigger wiring works end to end.

mock_provider "tencentcloud" {
  alias = "mock"
}

# Plan-only: the action block with both Required arguments is accepted by the
# provider schema.
run "action_config_plan" {
  command = plan

  providers = {
    tencentcloud = tencentcloud.mock
  }

  variables {
    workspace_id = "wsp-mock-0001"
    workflow_id  = "wf-mock-0001"
  }
}

# Apply: the terraform_data trigger is created, which fires the action invoke
# through the mock provider (no real cloud call).
run "invoke_action_apply" {
  command = apply

  providers = {
    tencentcloud = tencentcloud.mock
  }

  variables {
    workspace_id = "wsp-mock-0001"
    workflow_id  = "wf-mock-0001"
  }

  assert {
    condition     = terraform_data.unbind_trigger.output == "unbind databuddy workflow bundle"
    error_message = "trigger resource output should echo the unbind action input"
  }

  assert {
    condition     = terraform_data.unbind_trigger.id != null && terraform_data.unbind_trigger.id != ""
    error_message = "trigger resource should have been created so the action trigger fired"
  }
}
