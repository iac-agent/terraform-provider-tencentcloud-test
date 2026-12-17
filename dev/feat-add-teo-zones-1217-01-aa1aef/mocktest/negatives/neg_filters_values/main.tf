provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing required filters.values
data "tencentcloud_teo_zones_1217_01" "neg" {
  filters = [
    {
      name = "zone-name"
    },
  ]
}
