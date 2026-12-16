# Negative case: function_ids is documented as list(string), a bare string must
# be rejected by the provider schema.
# Expected: terraform validate exits non-zero with a type error.
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_teo_functions_1215_01" "neg" {
  zone_id      = "zone-mock1215"
  function_ids = "fn-mock0001"
}
