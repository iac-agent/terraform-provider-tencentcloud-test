provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration including the newly added version_stage argument.
resource "tencentcloud_ssm_secret_version" "with_stage" {
  secret_name   = var.secret_name
  version_id    = var.version_id
  secret_string = "s3cr3t-plaintext"
  version_stage = var.version_stage
}

# version_stage omitted (Optional + Computed): only secret_string is set.
resource "tencentcloud_ssm_secret_version" "stage_default" {
  secret_name   = var.secret_name
  version_id    = "v-mock-002"
  secret_string = "s3cr3t-plaintext-2"
}

# secret_binary instead of secret_string, version_stage omitted.
resource "tencentcloud_ssm_secret_version" "binary" {
  secret_name   = var.secret_name
  version_id    = "v-mock-003"
  secret_binary = "aGVsbG8gd29ybGQ="
}

output "with_stage_id" {
  value = tencentcloud_ssm_secret_version.with_stage.id
}

output "with_stage_version_stage" {
  value = tencentcloud_ssm_secret_version.with_stage.version_stage
}

output "stage_default_version_stage" {
  value = tencentcloud_ssm_secret_version.stage_default.version_stage
}

output "binary_id" {
  value = tencentcloud_ssm_secret_version.binary.id
}
