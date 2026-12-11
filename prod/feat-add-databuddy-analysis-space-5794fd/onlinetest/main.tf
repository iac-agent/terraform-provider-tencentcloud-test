provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Names are unique within the same enterprise and workspace; the prefix
  # provided at execution time plus a fixed suffix avoids clashing with real
  # existing analysis spaces.
  name = "${var.name_prefix}-tfagentflow"
}

# The online test creates only this new analysis space: no existing cloud
# resource is referenced, and `terraform test` destroys it at the end of the
# run, leaving no residue.
resource "tencentcloud_databuddy_analysis_space" "example" {
  workspace_id = var.workspace_id
  name         = local.name
  description  = var.description

  example_questions = var.example_questions
  report_style      = "TRACEABLE"
}
