provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Workspace names must be unique; the prefix provided at execution time plus
  # a fixed suffix avoids clashing with real existing workspaces.
  name = "${var.workspace_name_prefix}-tfagentflow"
}

# The online test creates only this new workspace: no existing cloud resource
# is referenced, and `terraform test` destroys it at the end of the run,
# leaving no residue.
resource "tencentcloud_databuddy_workspace" "example" {
  workspace_name   = local.name
  workspace_region = var.region
  description      = var.description
}
