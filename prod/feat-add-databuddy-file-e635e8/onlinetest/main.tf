provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # File names are unique within the same folder; the prefix provided at
  # execution time plus a fixed suffix avoids clashing with real existing files.
  file_name = "${var.file_name_prefix}-tfagentflow.py"
}

# The online test creates only this new DataBuddy file: no existing cloud
# resource is referenced, and `terraform test` destroys it at the end of the
# run, leaving no residue.
resource "tencentcloud_databuddy_file" "example" {
  workspace_id       = var.workspace_id
  file_name          = local.file_name
  parent_folder_path = var.parent_folder_path
  file_type          = var.file_type

  # extract_archive stays at its safe default (false) so that CreateFile is
  # synchronous and returns a FileId.
  storage = {
    storage_type = 0
    content      = var.file_content
  }
}
