provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_ssm_secret_version_v2 adds a new version to an existing SSM
# secret via PutSecretValue (ssm v20190923).
#
# Full configuration: both Required arguments (secret_name / version_id) plus
# every Optional argument including the newly added version_stage field.
resource "tencentcloud_ssm_secret_version_v2" "full" {
  secret_name    = "tf-mock-secret"
  version_id     = "v-mock-0001"
  secret_string  = "tf-mock-plaintext-value"
  version_stage  = "Stage_Current"
}

# Configuration with the new version_stage field omitted: it is Optional, so
# plan must succeed without it.
resource "tencentcloud_ssm_secret_version_v2" "without_stage" {
  secret_name   = "tf-mock-secret"
  version_id    = "v-mock-0002"
  secret_string = "tf-mock-plaintext-value"
}

# Minimal configuration: only the Required arguments; every Optional argument
# (secret_binary / secret_string / secret_string_wo / version_stage) omitted.
# Plan must accept it (schema-level, no exactly-one-of constraint is enforced
# at plan time by the provider schema).
resource "tencentcloud_ssm_secret_version_v2" "minimal" {
  secret_name = "tf-mock-secret"
  version_id  = "v-mock-0003"
}

# Write-only secret value: secret_string_wo is Optional + WriteOnly; the value
# is sent to PutSecretValue but never persisted in plan/state.
resource "tencentcloud_ssm_secret_version_v2" "write_only" {
  secret_name       = "tf-mock-secret"
  version_id        = "v-mock-0004"
  secret_string_wo  = "tf-mock-write-only-value"
  version_stage     = "Stage_Current"
}

output "full_id" {
  value = tencentcloud_ssm_secret_version_v2.full.id
}

output "without_stage_id" {
  value = tencentcloud_ssm_secret_version_v2.without_stage.id
}

output "minimal_id" {
  value = tencentcloud_ssm_secret_version_v2.minimal.id
}

output "write_only_id" {
  value = tencentcloud_ssm_secret_version_v2.write_only.id
}
