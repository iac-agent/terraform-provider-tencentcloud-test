provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_unbind_workflow_bundle is a Framework action: a
# one-time UnbindWorkflowBundle invocation that unbinds a workflow bundle.
# Actions hold no state and expose no referenceable attributes; they are
# declared with an `action` block and invoked during apply via
# lifecycle.action_trigger (see terraform_data below), or explicitly with
# `terraform apply -invoke=action.<type>.<label>`.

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
