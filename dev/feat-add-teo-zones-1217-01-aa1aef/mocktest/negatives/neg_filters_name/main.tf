provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing required filters.name
data "tencentcloud_teo_zones_1217_01" "neg" {
  filters = [
    {
      values = ["mock-1217.example.com"]
    },
  ]
}
