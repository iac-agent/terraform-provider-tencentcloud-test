provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Workflow names are unique within the same workspace; the prefix provided at
  # execution time plus a fixed suffix avoids clashing with real existing
  # workflows.
  workflow_name = "${var.name_prefix}-tfagentflow"
}

# The online test creates only this new workflow: no existing cloud resource is
# referenced, and `terraform test` destroys it at the end of the run, leaving
# no residue. Only the Required arguments (workspace_id, base_info with
# workflow_name) plus the in-place-updatable base_info.description and
# advance_config are configured, so the second run block exercises
# UpdateWorkflow instead of a destroy/recreate.
resource "tencentcloud_databuddy_workflow" "example" {
  workspace_id = var.workspace_id

  base_info = {
    workflow_name = local.workflow_name
    description   = var.description
  }

  advance_config = {
    queuing_mode       = "ON"
    max_concurrent_num = 1
  }
}
