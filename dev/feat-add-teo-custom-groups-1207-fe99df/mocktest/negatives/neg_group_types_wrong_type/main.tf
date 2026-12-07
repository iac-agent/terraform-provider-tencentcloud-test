# Negative case: group_types is documented as list(string), a bare string must
# be rejected by the provider schema.
# Expected: terraform validate exits non-zero with a type error.
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_teo_custom_groups_1207" "neg" {
  zone_id     = "zone-mock1207"
  group_types = "UA"
}
