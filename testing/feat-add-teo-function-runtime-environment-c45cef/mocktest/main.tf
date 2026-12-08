provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

# Fully specified runtime environment: every element of `environment_variables`
# sets the three newly added block attributes (key / value / type).
resource "tencentcloud_teo_function_runtime_environment" "full" {
  zone_id     = var.zone_id
  function_id = var.function_id

  environment_variables {
    key   = "TF_TEST_ALPHA"
    value = "alpha-value"
    type  = "string"
  }

  environment_variables {
    key   = "TF_TEST_BETA"
    value = "{\"feature\":\"beta\",\"enabled\":true}"
    type  = "json"
  }

  environment_variables {
    key   = "TF_TEST_GAMMA"
    value = "gamma-value"
    type  = "string"
  }
}

# Minimal block: only the required `key` is configured, so the Optional
# `value` / `type` attributes must be accepted by the schema without any value.
resource "tencentcloud_teo_function_runtime_environment" "minimal_env" {
  zone_id     = var.zone_id
  function_id = "ef-minimal001"

  environment_variables {
    key = "TF_TEST_ONLY_KEY"
  }
}

output "full_id" {
  value = tencentcloud_teo_function_runtime_environment.full.id
}

output "full_environment_variables" {
  value = tencentcloud_teo_function_runtime_environment.full.environment_variables
}
