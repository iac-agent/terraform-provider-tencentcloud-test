# Negative case: instance_id is a Required argument, so omitting it must be
# rejected by `terraform validate` with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

ephemeral "tencentcloud_cetcd_credential" "example" {}
