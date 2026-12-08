# Schema-level (plan) tests for tencentcloud_teo_function_runtime_environment.
#
# This file intentionally contains no override_resource block: the value under
# test is the provider schema itself, i.e. that the configuration (including the
# environment_variables key/value/type attributes) is accepted by the provider
# during plan. No cloud API is invoked at plan time, so the placeholder
# credentials in variables.tf are enough.

run "plan_full_environment_variables" {
  command = plan

  assert {
    condition     = length(tencentcloud_teo_function_runtime_environment.full.environment_variables) == 3
    error_message = "environment_variables should keep the three configured blocks"
  }

  assert {
    condition     = tencentcloud_teo_function_runtime_environment.full.environment_variables[0].key == "TF_TEST_ALPHA" && tencentcloud_teo_function_runtime_environment.full.environment_variables[0].value == "alpha-value" && tencentcloud_teo_function_runtime_environment.full.environment_variables[0].type == "string"
    error_message = "the first environment variable should keep key/value/type = TF_TEST_ALPHA/alpha-value/string"
  }

  assert {
    condition     = tencentcloud_teo_function_runtime_environment.full.environment_variables[1].type == "json" && jsondecode(tencentcloud_teo_function_runtime_environment.full.environment_variables[1].value).feature == "beta"
    error_message = "the second environment variable should keep type = json and a JSON-decodable value"
  }

  assert {
    condition     = tencentcloud_teo_function_runtime_environment.full.zone_id == var.zone_id && tencentcloud_teo_function_runtime_environment.full.function_id == var.function_id
    error_message = "zone_id/function_id should keep the configured values"
  }
}

run "plan_minimal_environment_variable_block" {
  command = plan

  assert {
    condition     = length(tencentcloud_teo_function_runtime_environment.minimal_env.environment_variables) == 1
    error_message = "a single environment_variables block should stay a single element list"
  }

  assert {
    condition     = tencentcloud_teo_function_runtime_environment.minimal_env.environment_variables[0].key == "TF_TEST_ONLY_KEY"
    error_message = "the required key attribute should keep the configured value when value/type are omitted"
  }
}
