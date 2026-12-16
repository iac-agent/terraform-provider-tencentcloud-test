# Mock tests for tencentcloud_databuddy_folder
# (CreateFolder / GetFolder / UpdateFolder / DeleteFolder, databuddy v20260715).
#
# override_resource supplies the state Terraform sees after the mocked
# CreateFolder -> GetFolder read-back. Values are self-consistent fake cloud
# values (no real API call); plan runs exercise the real provider schema
# validation, apply runs verify the configuration is accepted end to end and
# that outputs / references resolve.

override_resource {
  target = tencentcloud_databuddy_folder.full
  values = {
    id           = "wsp-mock-0001#folder-mock-0001"
    workspace_id = "wsp-mock-0001"
    folder_id    = "folder-mock-0001"
    folder_name  = "tf-mock-folder"
    folder_type  = "FOLDER"
    parent_folder = {
      folder_id = "folder-mock-parent"
      path_name = "/tf-mock"
    }
    git_config = null
  }
}

override_resource {
  target = tencentcloud_databuddy_folder.minimal
  values = {
    id            = "wsp-mock-0002#folder-mock-0002"
    workspace_id  = "wsp-mock-0002"
    folder_id     = "folder-mock-0002"
    folder_name   = "tf-mock-folder-min"
    folder_type   = "FOLDER"
    parent_folder = null
    git_config    = null
  }
}

override_resource {
  target = tencentcloud_databuddy_folder.git_folder
  values = {
    id           = "wsp-mock-0003#folder-mock-0003"
    workspace_id = "wsp-mock-0003"
    folder_id    = "folder-mock-0003"
    folder_name  = "tf-mock-git-folder"
    folder_type  = "GIT_FOLDER"
    parent_folder = null
    git_config = {
      repo_url         = "https://git.example.com/tf-mock/repo.git"
      branch           = "main"
      auth_config_name = "tf-mock-git-auth"
      sparse_checkout = {
        enabled   = true
        cone_mode = true
        patterns  = ["src/module-a/", "docs/"]
      }
    }
  }
}

# --- Schema/plan phase: the provider validates the configuration against the
# schema during plan, so these runs exercise the real schema acceptance. ---

run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_folder.full.workspace_id == "wsp-mock-0001" && tencentcloud_databuddy_folder.full.folder_name == "tf-mock-folder" && tencentcloud_databuddy_folder.full.folder_type == "FOLDER"
    error_message = "required arguments workspace_id / folder_name / folder_type should be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.full.parent_folder.folder_id == "folder-mock-parent" && tencentcloud_databuddy_folder.full.parent_folder.path_name == "/tf-mock"
    error_message = "nested optional parent_folder attributes folder_id / path_name should plan correctly"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.full.git_config == null
    error_message = "unset optional git_config should stay null in plan"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_folder.minimal.workspace_id == "wsp-mock-0002" && tencentcloud_databuddy_folder.minimal.folder_name == "tf-mock-folder-min" && tencentcloud_databuddy_folder.minimal.parent_folder == null && tencentcloud_databuddy_folder.minimal.git_config == null
    error_message = "minimal config with only required arguments should pass plan with optional attributes unset"
  }
}

run "plan_git_folder_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_folder.git_folder.folder_type == "GIT_FOLDER" && tencentcloud_databuddy_folder.git_folder.git_config.repo_url == "https://git.example.com/tf-mock/repo.git" && tencentcloud_databuddy_folder.git_folder.git_config.branch == "main" && tencentcloud_databuddy_folder.git_folder.git_config.auth_config_name == "tf-mock-git-auth"
    error_message = "GIT_FOLDER config with nested git_config repo_url / branch / auth_config_name should plan correctly"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.git_folder.git_config.sparse_checkout.enabled == true && tencentcloud_databuddy_folder.git_folder.git_config.sparse_checkout.cone_mode == true && length(tencentcloud_databuddy_folder.git_folder.git_config.sparse_checkout.patterns) == 2
    error_message = "nested sparse_checkout bools and patterns list should plan correctly"
  }
}

# --- Apply phase with override: verify the configuration is accepted and
# mocked state / outputs / references resolve. ---

run "apply_full_folder" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_folder.full.folder_id == "folder-mock-0001" && tencentcloud_databuddy_folder.full.id == "wsp-mock-0001#folder-mock-0001"
    error_message = "computed folder_id and composite id should come from the mocked CreateFolder/GetFolder values"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.full.workspace_id == "wsp-mock-0001" && tencentcloud_databuddy_folder.full.folder_name == "tf-mock-folder" && tencentcloud_databuddy_folder.full.parent_folder.path_name == "/tf-mock"
    error_message = "configured workspace_id / folder_name / parent_folder should be persisted in state"
  }

  assert {
    condition     = output.full_folder_id == "folder-mock-0001" && output.full_folder_composite_id == "wsp-mock-0001#folder-mock-0001"
    error_message = "outputs referencing the resource should resolve to the mocked folder_id and composite id"
  }
}

run "apply_git_folder" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_folder.git_folder.id == "wsp-mock-0003#folder-mock-0003" && tencentcloud_databuddy_folder.git_folder.folder_type == "GIT_FOLDER"
    error_message = "git folder composite id and folder_type should be persisted in state"
  }

  assert {
    condition     = tencentcloud_databuddy_folder.git_folder.git_config.branch == "main" && length(tencentcloud_databuddy_folder.git_folder.git_config.sparse_checkout.patterns) == 2 && tencentcloud_databuddy_folder.git_folder.git_config.sparse_checkout.patterns[1] == "docs/" && output.git_folder_repo_url == "https://git.example.com/tf-mock/repo.git"
    error_message = "git_config nested attributes and the output reference should resolve to the configured/mocked values"
  }
}
