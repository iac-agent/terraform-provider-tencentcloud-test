# Negative case: the Required nested argument filters[].values is missing.
# Expected: terraform validate exits non-zero with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_teo_acceleration_domains_1216_01" "neg" {
  zone_id = "zone-mock1216"

  filters = [
    {
      name = "domain-name"
    },
  ]
}
