# Apply (mock) tests for tencentcloud_teo_function_runtime_environment.
#
# override_resource replaces the values Terraform persists after apply, so the
# provider Create/Read/Update/Delete code never talks to the cloud API. The
# state id of this resource is the composite `<zone_id>#<function_id>` built by
# resourceTencentCloudTeoFunctionRuntimeEnvironmentCreate, so the id shape is
# asserted here; the plan-only file (schema test) is what validates the
# environment_variables key/value/type schema itself.
#
# Only the top-level attributes are mocked: Terraform keeps the configured
# environment_variables blocks for nested (list of object) arguments, so the
# mocked runtime environment list is deliberately not redefined here.

override_resource {
  target = tencentcloud_teo_function_runtime_environment.full
  values = {
    id          = "zone-2qtuhspy7cr6#ef-txx7fnua"
    zone_id     = "zone-2qtuhspy7cr6"
    function_id = "ef-txx7fnua"
  }
}

override_resource {
  target = tencentcloud_teo_function_runtime_environment.minimal_env
  values = {
    id          = "zone-2qtuhspy7cr6#ef-minimal001"
    zone_id     = "zone-2qtuhspy7cr6"
    function_id = "ef-minimal001"
  }
}

run "apply_full_environment_variables" {
  command = apply

  assert {
    condition     = tencentcloud_teo_function_runtime_environment.full.id == "zone-2qtuhspy7cr6#ef-txx7fnua"
    error_message = "id should be the composite <zone_id>#<function_id> state id used by this resource"
  }

  assert {
    condition     = can(regex("^zone-[0-9a-z]+#ef-[0-9a-z]+$", tencentcloud_teo_function_runtime_environment.full.id))
    error_message = "id should match the zone-<id>#ef-<id> composite format"
  }

  assert {
    condition     = length(tencentcloud_teo_function_runtime_environment.full.environment_variables) == 3 && tencentcloud_teo_function_runtime_environment.full.environment_variables[2].key == "TF_TEST_GAMMA" && tencentcloud_teo_function_runtime_environment.full.environment_variables[2].type == "string"
    error_message = "the runtime environment should expose the three configured variables, last one being TF_TEST_GAMMA/string"
  }

  assert {
    condition     = output.full_id == tencentcloud_teo_function_runtime_environment.full.id
    error_message = "the full_id output should resolve to the resource id"
  }

  assert {
    condition     = length(output.full_environment_variables) == 3 && output.full_environment_variables[1].value == "{\"feature\":\"beta\",\"enabled\":true}"
    error_message = "the full_environment_variables output should resolve the JSON typed variable value"
  }

  assert {
    condition     = tencentcloud_teo_function_runtime_environment.minimal_env.id == "zone-2qtuhspy7cr6#ef-minimal001" && tencentcloud_teo_function_runtime_environment.minimal_env.environment_variables[0].key == "TF_TEST_ONLY_KEY"
    error_message = "the block configuring only the required key should be accepted and persist TF_TEST_ONLY_KEY"
  }
}
