provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_unbind_workflow_bundle is a Framework action: a
# one-time UnbindWorkflowBundle invocation (databuddy v20260715) that unbinds a
# workflow bundle from the workflow identified by workspace_id + workflow_id.
# An action holds no state and exposes no referenceable attributes, so the
# online verification is that the real cloud call succeeds (any API error halts
# the apply through on_failure = halt) and the action_trigger wiring fires it
# end to end.
#
# The test only unbinds the workflow explicitly provided at execution time: it
# creates no cloud resource and references no pre-existing resource, so
# `terraform test` destroys the terraform_data trigger afterwards, leaving no
# residue behind.

action "tencentcloud_databuddy_unbind_workflow_bundle" "unbind" {
  config {
    workspace_id = var.workspace_id
    workflow_id  = var.workflow_id
  }
}

# Built-in trigger resource: creating it invokes the action above.
resource "terraform_data" "unbind_trigger" {
  input = "unbind databuddy workflow bundle"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_databuddy_unbind_workflow_bundle.unbind]
      on_failure = halt
    }
  }
}
