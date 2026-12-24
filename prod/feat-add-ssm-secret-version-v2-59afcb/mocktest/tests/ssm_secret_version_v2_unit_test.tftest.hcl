# Mock tests for tencentcloud_ssm_secret_version_v2 (ssm v20190923 /
# PutSecretValue), focused on the newly added version_stage field.
#
# override_resource substitutes the provider's CRUD callbacks with a fixed
# state standing in for the read-back after PutSecretValue: the resource id is
# "<secret_name>#<version_id>". Under override the provider's Create/Read/
# Update are not executed, so the assertions below cover config acceptance
# (real schema validation during plan), reference/output resolution and state
# composition; mocked values are self-invented placeholders.

override_resource {
  target = tencentcloud_ssm_secret_version_v2.full
  values = {
    id             = "tf-mock-secret#v-mock-0001"
    secret_name    = "tf-mock-secret"
    version_id     = "v-mock-0001"
    secret_binary  = null
    secret_string  = "tf-mock-plaintext-value"
    version_stage  = "Stage_Current"
  }
}

override_resource {
  target = tencentcloud_ssm_secret_version_v2.without_stage
  values = {
    id            = "tf-mock-secret#v-mock-0002"
    secret_name   = "tf-mock-secret"
    version_id    = "v-mock-0002"
    secret_binary = null
    secret_string = "tf-mock-plaintext-value"
    version_stage = null
  }
}

override_resource {
  target = tencentcloud_ssm_secret_version_v2.minimal
  values = {
    id             = "tf-mock-secret#v-mock-0003"
    secret_name    = "tf-mock-secret"
    version_id     = "v-mock-0003"
    secret_binary  = null
    secret_string  = null
    version_stage  = null
  }
}

override_resource {
  target = tencentcloud_ssm_secret_version_v2.write_only
  values = {
    id             = "tf-mock-secret#v-mock-0004"
    secret_name    = "tf-mock-secret"
    version_id     = "v-mock-0004"
    secret_binary  = null
    secret_string  = null
    version_stage  = "Stage_Current"
  }
}

# Schema-level check: full config with the new version_stage field set passes
# provider plan validation.
run "plan_full_with_version_stage" {
  command = plan

  assert {
    condition = (
      tencentcloud_ssm_secret_version_v2.full.secret_name == "tf-mock-secret" &&
      tencentcloud_ssm_secret_version_v2.full.version_id == "v-mock-0001"
    )
    error_message = "required arguments secret_name/version_id should be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_ssm_secret_version_v2.full.version_stage == "Stage_Current"
    error_message = "new optional version_stage field should be accepted during plan"
  }
}

# Schema-level check: the new version_stage field omitted still plans cleanly.
run "plan_without_version_stage" {
  command = plan

  assert {
    condition     = tencentcloud_ssm_secret_version_v2.without_stage.secret_string == "tf-mock-plaintext-value"
    error_message = "secret_string should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_ssm_secret_version_v2.without_stage.version_stage == null
    error_message = "optional version_stage should stay null when omitted"
  }
}

# Schema-level check: minimal config with only Required arguments passes plan;
# all optional arguments stay unset.
run "plan_minimal_config" {
  command = plan

  assert {
    condition = (
      tencentcloud_ssm_secret_version_v2.minimal.version_stage == null &&
      tencentcloud_ssm_secret_version_v2.minimal.secret_binary == null &&
      tencentcloud_ssm_secret_version_v2.minimal.secret_string == null
    )
    error_message = "omitted optional attributes should stay null in plan"
  }
}

# Schema-level check: write-only secret_string_wo is accepted together with
# version_stage during plan.
run "plan_write_only_secret" {
  command = plan

  assert {
    condition = (
      tencentcloud_ssm_secret_version_v2.write_only.secret_name == "tf-mock-secret" &&
      tencentcloud_ssm_secret_version_v2.write_only.version_stage == "Stage_Current"
    )
    error_message = "secret_string_wo with version_stage should be accepted during plan"
  }
}

# apply+override: verifies the configuration is accepted end to end, the mocked
# "<secret_name>#<version_id>" id and outputs resolve.
run "apply_full_secret_version" {
  command = apply

  assert {
    condition = (
      tencentcloud_ssm_secret_version_v2.full.id == "tf-mock-secret#v-mock-0001" &&
      output.full_id == "tf-mock-secret#v-mock-0001"
    )
    error_message = "resource id and output should expose the mocked secret_name#version_id id"
  }

  assert {
    condition = (
      tencentcloud_ssm_secret_version_v2.full.version_stage == "Stage_Current" &&
      tencentcloud_ssm_secret_version_v2.full.secret_string == "tf-mock-plaintext-value"
    )
    error_message = "configured version_stage and secret_string should be retained in state"
  }

  assert {
    condition = (
      tencentcloud_ssm_secret_version_v2.write_only.id == "tf-mock-secret#v-mock-0004" &&
      output.write_only_id == "tf-mock-secret#v-mock-0004" &&
      tencentcloud_ssm_secret_version_v2.write_only.secret_string == null
    )
    error_message = "write-only resource id/output should resolve and secret_string should stay null"
  }
}
