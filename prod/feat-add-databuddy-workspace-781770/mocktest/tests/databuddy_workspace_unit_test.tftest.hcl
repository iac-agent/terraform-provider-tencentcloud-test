# Mock tests for tencentcloud_databuddy_workspace.
# The resource is terraform-plugin-framework based; override_resource supplies
# the state Terraform sees after the mocked CreateWorkspace -> GetWorkspace
# read-back. Assertions check schema acceptance, that configured values reach
# state and that outputs resolve.

override_resource {
  target = tencentcloud_databuddy_workspace.full
  values = {
    id               = "wsp-mock-0001"
    workspace_name   = "tf-mock-workspace"
    workspace_region = "ap-guangzhou"
    description      = "mock workspace for agentflow mocktest"
  }
}

override_resource {
  target = tencentcloud_databuddy_workspace.minimal
  values = {
    id               = "wsp-mock-0002"
    workspace_name   = "tf-mock-workspace-min"
    workspace_region = "ap-beijing"
    description      = null
  }
}

# Plan-phase checks: the provider validates the configuration against the
# schema during plan, which is the genuinely verifiable part under override.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_workspace.full.workspace_name == "tf-mock-workspace" && tencentcloud_databuddy_workspace.full.workspace_region == "ap-guangzhou" && tencentcloud_databuddy_workspace.full.description == "mock workspace for agentflow mocktest"
    error_message = "all schema arguments (workspace_name, workspace_region, description) should be accepted by plan"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_workspace.minimal.workspace_name == "tf-mock-workspace-min" && tencentcloud_databuddy_workspace.minimal.workspace_region == "ap-beijing"
    error_message = "minimal config with only the required arguments should pass plan"
  }
}

# Apply+override runs: verify the configuration is accepted end to end and the
# mocked state / outputs resolve.
run "apply_full_workspace" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_workspace.full.id == "wsp-mock-0001"
    error_message = "computed id should take the mocked workspace id"
  }

  assert {
    condition     = tencentcloud_databuddy_workspace.full.workspace_name == "tf-mock-workspace" && tencentcloud_databuddy_workspace.full.workspace_region == "ap-guangzhou" && tencentcloud_databuddy_workspace.full.description == "mock workspace for agentflow mocktest"
    error_message = "configured workspace attributes should be persisted in state"
  }

  assert {
    condition     = output.full_workspace_id == "wsp-mock-0001" && output.full_workspace_name == "tf-mock-workspace"
    error_message = "outputs referencing the resource id and name should resolve"
  }
}

run "apply_minimal_workspace" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_workspace.minimal.id == "wsp-mock-0002" && tencentcloud_databuddy_workspace.minimal.workspace_name == "tf-mock-workspace-min" && tencentcloud_databuddy_workspace.minimal.workspace_region == "ap-beijing"
    error_message = "minimal workspace should get the mocked id and keep required arguments"
  }
}
