provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Folder names are unique within the same workspace; the prefix provided at
  # execution time plus a fixed suffix avoids clashing with real existing
  # folders.
  name          = "${var.folder_name}-tfagentflow"
  name_updated  = "${var.folder_name_updated}-tfagentflow"
  folder_type   = "FOLDER"
}

# The online test creates only this new folder: no existing cloud resource is
# referenced, and `terraform test` destroys it at the end of the run, leaving
# no residue.
resource "tencentcloud_databuddy_folder" "example" {
  workspace_id = var.workspace_id
  folder_name  = local.name
  folder_type  = local.folder_type
}
