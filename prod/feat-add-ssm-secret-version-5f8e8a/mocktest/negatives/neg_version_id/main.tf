# Negative case: version_id is a Required argument, so omitting it must be
# rejected by `terraform validate` with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_ssm_secret_version" "example" {
  secret_name   = "tf-test-secret"
  secret_string = "s3cr3t-plaintext"
}
