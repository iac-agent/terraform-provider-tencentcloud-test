provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing required filters.name
data "tencentcloud_teo_zones_1215" "neg" {
  filters = [
    {
      values = ["zone-mock1215.example.com"]
    },
  ]
}
