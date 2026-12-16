# Negative case: the Required argument zone_id is missing.
# Expected: terraform validate exits non-zero with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_teo_functions_1215_01" "neg" {
  function_ids = ["fn-mock0001"]
}
