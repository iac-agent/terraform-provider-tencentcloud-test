# Negative case: secret_name is a Required argument, so omitting it must be
# rejected by `terraform validate` with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_ssm_secret_version" "example" {
  version_id    = "v-mock-001"
  secret_string = "s3cr3t-plaintext"
}
