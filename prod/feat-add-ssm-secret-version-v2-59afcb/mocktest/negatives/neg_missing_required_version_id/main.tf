provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: required argument version_id is missing.
resource "tencentcloud_ssm_secret_version_v2" "neg" {
  secret_name   = "tf-mock-secret"
  secret_string = "tf-mock-plaintext-value"
}
