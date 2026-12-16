provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: a plain FOLDER with every Optional argument of
# CreateFolder covered (nested parent_folder locator). Mock tests never call
# the real cloud API.
resource "tencentcloud_databuddy_folder" "full" {
  workspace_id = "wsp-mock-0001"
  folder_name  = "tf-mock-folder"
  folder_type  = "FOLDER"

  parent_folder = {
    folder_id = "folder-mock-parent"
    path_name = "/tf-mock"
  }
}

# Minimal configuration: only the required CreateFolder arguments
# (workspace_id + folder_name + folder_type); every optional attribute unset.
resource "tencentcloud_databuddy_folder" "minimal" {
  workspace_id = "wsp-mock-0002"
  folder_name  = "tf-mock-folder-min"
  folder_type  = "FOLDER"
}

# GIT_FOLDER configuration: exercises the nested git_config /
# sparse_checkout attributes (enabled / cone_mode / patterns list).
resource "tencentcloud_databuddy_folder" "git_folder" {
  workspace_id = "wsp-mock-0003"
  folder_name  = "tf-mock-git-folder"
  folder_type  = "GIT_FOLDER"

  git_config = {
    repo_url = "https://git.example.com/tf-mock/repo.git"
    branch   = "main"

    auth_config_name = "tf-mock-git-auth"

    sparse_checkout = {
      enabled   = true
      cone_mode = true
      patterns  = ["src/module-a/", "docs/"]
    }
  }
}

output "full_folder_id" {
  value = tencentcloud_databuddy_folder.full.folder_id
}

output "full_folder_composite_id" {
  value = tencentcloud_databuddy_folder.full.id
}

output "git_folder_repo_url" {
  value = tencentcloud_databuddy_folder.git_folder.git_config.repo_url
}
