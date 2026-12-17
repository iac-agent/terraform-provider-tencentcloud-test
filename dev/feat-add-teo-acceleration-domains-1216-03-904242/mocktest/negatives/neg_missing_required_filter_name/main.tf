provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Filters element missing its required name attribute.
data "tencentcloud_teo_acceleration_domains_1216_03" "neg" {
  zone_id = "zone-mock121603"

  filters = [
    {
      values = ["mock121603.example.com"]
    },
  ]
}
