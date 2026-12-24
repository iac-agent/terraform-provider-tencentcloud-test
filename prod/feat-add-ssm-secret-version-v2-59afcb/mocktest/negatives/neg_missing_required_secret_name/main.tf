provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: required argument secret_name is missing.
resource "tencentcloud_ssm_secret_version_v2" "neg" {
  version_id    = "v-mock-neg1"
  secret_string = "tf-mock-plaintext-value"
}
