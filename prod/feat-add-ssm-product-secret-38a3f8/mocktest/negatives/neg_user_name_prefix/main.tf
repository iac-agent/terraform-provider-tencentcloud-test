# Negative case: user_name_prefix is a Required argument, so omitting it must
# be rejected by `terraform validate` with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_ssm_product_secret" "example" {
  secret_name  = "tf-ssm-product-secret-mock-neg"
  product_name = "Mysql"
  instance_id  = "cdb-mock0001"
  domains      = ["%"]

  privileges_list {
    privilege_name = "GlobalPrivileges"
    privileges     = ["SELECT"]
  }
}
