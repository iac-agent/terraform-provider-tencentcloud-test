provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full workspace: every argument accepted by CreateWorkspace / UpdateWorkspace
# (workspace_name, workspace_region, description).
resource "tencentcloud_databuddy_workspace" "full" {
  workspace_name   = "tf-mock-workspace"
  workspace_region = "ap-guangzhou"
  description      = "mock workspace for agentflow mocktest"
}

# Minimal workspace: only the required arguments; the Optional+Computed
# description stays unset and must still pass plan.
resource "tencentcloud_databuddy_workspace" "minimal" {
  workspace_name   = "tf-mock-workspace-min"
  workspace_region = "ap-beijing"
}

output "full_workspace_id" {
  value = tencentcloud_databuddy_workspace.full.id
}

output "full_workspace_name" {
  value = tencentcloud_databuddy_workspace.full.workspace_name
}
