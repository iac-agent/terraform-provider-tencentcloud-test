# Schema-level and apply+override mock tests for tencentcloud_ssm_secret_version
# (SSM v20190923, main API PutSecretValue).
#
# This task adds the `version_stage` argument (VersionStage in PutSecretValue,
# Optional + Computed). Schema validation happens during plan, which is the
# part with real verification power against the provider schema; apply runs use
# override_resource so no real cloud API is called.

override_resource {
  target = tencentcloud_ssm_secret_version.with_stage
  values = {
    id            = "tf-test-secret#v-mock-001"
    secret_name   = "tf-test-secret"
    version_id    = "v-mock-001"
    secret_string = "s3cr3t-plaintext"
    version_stage = "Stage_Current"
  }
}

override_resource {
  target = tencentcloud_ssm_secret_version.stage_default
  values = {
    id            = "tf-test-secret#v-mock-002"
    secret_name   = "tf-test-secret"
    version_id    = "v-mock-002"
    secret_string = "s3cr3t-plaintext-2"
    version_stage = "Stage_Current"
  }
}

override_resource {
  target = tencentcloud_ssm_secret_version.binary
  values = {
    id            = "tf-test-secret#v-mock-003"
    secret_name   = "tf-test-secret"
    version_id    = "v-mock-003"
    secret_binary = "aGVsbG8gd29ybGQ="
  }
}

run "plan_with_version_stage" {
  command = plan

  assert {
    condition     = tencentcloud_ssm_secret_version.with_stage.version_stage == "Stage_Current"
    error_message = "version_stage should be accepted by the provider schema with the configured value"
  }

  assert {
    condition     = tencentcloud_ssm_secret_version.with_stage.secret_name == "tf-test-secret" && tencentcloud_ssm_secret_version.with_stage.version_id == "v-mock-001"
    error_message = "secret_name / version_id (both ForceNew Required) should keep the configured values"
  }

  assert {
    condition     = tencentcloud_ssm_secret_version.with_stage.secret_string == "s3cr3t-plaintext"
    error_message = "secret_string should keep the configured plaintext value"
  }
}

run "plan_without_version_stage" {
  command = plan

  assert {
    condition     = tencentcloud_ssm_secret_version.stage_default.secret_name == "tf-test-secret" && tencentcloud_ssm_secret_version.stage_default.version_id == "v-mock-002"
    error_message = "config omitting the Optional+Computed version_stage should still plan"
  }

  assert {
    condition     = tencentcloud_ssm_secret_version.binary.secret_binary == "aGVsbG8gd29ybGQ="
    error_message = "secret_binary should be accepted as the ExactlyOneOf alternative to secret_string"
  }
}

run "apply_with_version_stage" {
  command = apply

  assert {
    condition     = tencentcloud_ssm_secret_version.with_stage.id != ""
    error_message = "resource id should be populated in state"
  }

  assert {
    condition     = tencentcloud_ssm_secret_version.with_stage.version_stage == "Stage_Current"
    error_message = "version_stage should resolve to the configured stage"
  }

  assert {
    condition     = output.with_stage_id == tencentcloud_ssm_secret_version.with_stage.id && output.with_stage_version_stage == "Stage_Current"
    error_message = "outputs should resolve from the resource attributes"
  }
}

run "apply_stage_default_and_binary" {
  command = apply

  assert {
    condition     = tencentcloud_ssm_secret_version.stage_default.id != "" && tencentcloud_ssm_secret_version.binary.id != ""
    error_message = "both resources should have an id after apply"
  }

  assert {
    condition     = output.binary_id == tencentcloud_ssm_secret_version.binary.id && output.stage_default_version_stage == tencentcloud_ssm_secret_version.stage_default.version_stage
    error_message = "outputs for the omitted-version_stage and binary resources should resolve"
  }
}
