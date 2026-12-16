provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing required filters.name
data "tencentcloud_teo_acceleration_domains_1216_03" "neg" {
  zone_id = "zone-mock1216"

  filters = [
    {
      values = ["mock1216.example.com"]
    },
  ]
}
